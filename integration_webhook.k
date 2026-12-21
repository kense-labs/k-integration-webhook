namespace integration_webhook;
import std;
import .internal.integration_webhook_core;

struct WebhookResult {
    ok:              bool = false,
    rc:              i64  = 0,
    duplicate:       bool = false,
    retry_after_sec: i64  = 0,
}

inline fn webhook_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "webhook_endpoint_must_be_https"; }
    if rc == 2 { return "webhook_timestamp_outside_window"; }
    if rc == 3 { return "webhook_signature_mismatch"; }
    if rc == 4 { return "rate_limited_retry_after"; }
    return "unknown_webhook_error";
}

inline fn compute_sig(secret: const u8[:], ts: i64, payload: const u8[:]) -> u64 {
    return integration_webhook_core::sign_event(secret, ts, payload);
}

inline fn dispatch_event(
    endpoint:     const u8[:],
    secret:       const u8[:],
    event_ts:     i64,
    now_sec:      i64,
    max_skew:     i64,
    payload:      const u8[:],
    sig:          u64,
    already_seen: bool,
    http_status:  i64,
    retry_after:  i64,
) -> WebhookResult {
    if !integration_webhook_core::is_https(endpoint) || max_skew < 0 {
        return WebhookResult { ok: false, rc: 1, .. };
    }
    let drift = integration_webhook_core::abs_i64(now_sec - event_ts);
    if drift > max_skew {
        return WebhookResult { ok: false, rc: 2, .. };
    }
    if integration_webhook_core::sign_event(secret, event_ts, payload) != sig {
        return WebhookResult { ok: false, rc: 3, .. };
    }
    if http_status == 429 {
        let wait = if retry_after > 0 { retry_after } else { 1 };
        return WebhookResult { ok: false, rc: 4, retry_after_sec: wait, .. };
    }
    return WebhookResult { ok: true, rc: 0, duplicate: already_seen, retry_after_sec: 0 };
}
