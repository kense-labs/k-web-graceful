import std;
import web_graceful from "..";

fn main() {
    // 01: clean drain to STOPPED before deadline
    var srv = web_graceful::new_server(3);
    assert(web_graceful::begin_drain(srv, 1000, 500));
    let r1 = web_graceful::drain_requests(srv, 2, 1200);
    assert(r1.ok && r1.phase == 1 && r1.inflight == 1 && !r1.accepting_new && !r1.clean_stop);
    let r2 = web_graceful::drain_requests(srv, 1, 1400);
    assert(r2.ok && r2.phase == 2 && r2.inflight == 0 && r2.clean_stop);

    // 02: diagnostics for already stopped & invalid completed count
    let e1 = web_graceful::drain_requests(srv, 0, 1450);
    assert(!e1.ok && e1.rc == 2 && web_graceful::graceful_diagnostic(e1.rc) == "server_already_stopped");
    var srv2 = web_graceful::new_server(2);
    assert(web_graceful::begin_drain(srv2, 100, 50));
    let e2 = web_graceful::drain_requests(srv2, 3, 120);
    assert(!e2.ok && e2.rc == 1 && web_graceful::graceful_diagnostic(e2.rc) == "invalid_drain_arguments");

    // 03: deadline reached forces stop with forced_drop > 0
    let r3 = web_graceful::drain_requests(srv2, 1, 150);
    assert(r3.ok && r3.phase == 2 && !r3.clean_stop && srv2.forced_drop == 1);
    // diagnostic coverage
    assert(web_graceful::graceful_diagnostic(0) == "ok");
    assert(web_graceful::graceful_diagnostic(1) == "invalid_drain_arguments");
    assert(web_graceful::graceful_diagnostic(2) == "server_already_stopped");
    assert(web_graceful::graceful_diagnostic(99) == "unknown_graceful_error");
    assert(web_graceful::graceful_diagnostic(-1) == "unknown_graceful_error");
    print("E2E OK");
}
