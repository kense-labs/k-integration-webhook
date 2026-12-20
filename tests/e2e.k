import std;
import integration_webhook from "..";

fn main() {
    // 01: valid signed dispatch at exact skew boundary & idempotent duplicate
    let sig = integration_webhook::compute_sig("whsec", 100, "{\"ok\":1}");
    let r1 = integration_webhook::dispatch_event("https://hooks.k.io/e", "whsec", 100, 130, 30, "{\"ok\":1}", sig, false, 200, 0);
    assert(r1.ok && !r1.duplicate && r1.retry_after_sec == 0);
    let r2 = integration_webhook::dispatch_event("https://hooks.k.io/e", "whsec", 100, 100, 30, "{\"ok\":1}", sig, true, 200, 0);
    assert(r2.ok && r2.duplicate);

    // 02: diagnostics for 429 rate limit, skew replay, bad sig, http URL
    let e1 = integration_webhook::dispatch_event("https://hooks.k.io/e", "whsec", 100, 100, 30, "{\"ok\":1}", sig, false, 429, 15);
    assert(!e1.ok && e1.rc == 4 && e1.retry_after_sec == 15 && integration_webhook::webhook_diagnostic(e1.rc) == "rate_limited_retry_after");
    let e2 = integration_webhook::dispatch_event("https://hooks.k.io/e", "whsec", 100, 131, 30, "{\"ok\":1}", sig, false, 200, 0);
    assert(!e2.ok && e2.rc == 2 && integration_webhook::webhook_diagnostic(e2.rc) == "webhook_timestamp_outside_window");
    let e3 = integration_webhook::dispatch_event("https://hooks.k.io/e", "whsec", 100, 100, 30, "{\"ok\":1}", sig ^ 1, false, 200, 0);
    assert(!e3.ok && e3.rc == 3 && integration_webhook::webhook_diagnostic(e3.rc) == "webhook_signature_mismatch");
    let e4 = integration_webhook::dispatch_event("http://hooks.k.io/e", "whsec", 100, 100, 30, "{\"ok\":1}", sig, false, 200, 0);
    assert(!e4.ok && e4.rc == 1 && integration_webhook::webhook_diagnostic(e4.rc) == "webhook_endpoint_must_be_https");

    // 03: isolated replay
    assert(integration_webhook::dispatch_event("https://a.io/h", "whsec", 100, 70, 30, "{\"ok\":1}", sig, false, 200, 0).ok);
    // diagnostic coverage
    assert(integration_webhook::webhook_diagnostic(0) == "ok");
    assert(integration_webhook::webhook_diagnostic(1) == "webhook_endpoint_must_be_https");
    assert(integration_webhook::webhook_diagnostic(2) == "webhook_timestamp_outside_window");
    assert(integration_webhook::webhook_diagnostic(3) == "webhook_signature_mismatch");
    assert(integration_webhook::webhook_diagnostic(4) == "rate_limited_retry_after");
    assert(integration_webhook::webhook_diagnostic(99) == "unknown_webhook_error");
    assert(integration_webhook::webhook_diagnostic(-1) == "unknown_webhook_error");
    print("E2E OK");
}
