import std;
import web_graceful from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let comps = [-1, 0, 1, 2, 3];
    let nows = [100, 149, 150, 200];
    for ci in 5 {
        for ni in 4 {
            var srv = web_graceful::new_server(2);
            assert(web_graceful::begin_drain(srv, 100, 50));
            let r = web_graceful::drain_requests(srv, comps[ci], nows[ni]);
            let exp = comps[ci] >= 0 && comps[ci] <= 2;
            let rem = 2 - comps[ci];
            let want_stopped = exp && (rem == 0 || nows[ni] >= 150);
            let want_clean = want_stopped && rem == 0;
            let post = if exp {
                r.rc == 0 && r.inflight == rem && (r.phase == 2) == want_stopped && r.clean_stop == want_clean
            } else {
                r.rc == 1 && srv.inflight == 2
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
