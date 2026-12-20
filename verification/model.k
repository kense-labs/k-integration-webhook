import std;
import integration_webhook from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let nows = [100, 130, 131];
    let statuses = [200, 429];
    let sig = integration_webhook::compute_sig("s", 100, "p");
    for ni in 3 {
        for sig_ok in 2 {
            for si in 2 {
                let s = if sig_ok == 1 { sig } else { sig ^ 1 };
                let r = integration_webhook::dispatch_event("https://h.io/x", "s", 100, nows[ni], 30, "p", s, false, statuses[si], 12);
                let exp = nows[ni] <= 130 && sig_ok == 1 && statuses[si] == 200;
                let post = if exp {
                    r.rc == 0 && r.retry_after_sec == 0
                } else if nows[ni] <= 130 && sig_ok == 1 && statuses[si] == 429 {
                    r.rc == 4 && r.retry_after_sec == 12
                } else {
                    r.rc != 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
