namespace integration_webhook_core;
import std;

inline fn is_https(u: const u8[:]) -> bool { return u.len >= 9 && u[..8] == "https://"; }

inline fn abs_i64(x: i64) -> i64 { return if x < 0 { -x } else { x }; }

inline fn sign_event(secret: const u8[:], ts: i64, payload: const u8[:]) -> u64 {
    var h: u64 = 1469598103934665603;
    for i in secret.len { h = (h ^ (secret[i] as u64)) * 1099511628211; }
    h = (h ^ (ts as u64)) * 1099511628211;
    for i in payload.len { h = (h ^ (payload[i] as u64)) * 1099511628211; }
    return h;
}
