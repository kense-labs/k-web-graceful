namespace web_graceful;
import std;
import .internal.web_graceful_core;

struct ServerDrain {
    phase:       i64 = 0, // 0=RUNNING, 1=DRAINING, 2=STOPPED
    inflight:    i64 = 0,
    deadline_ms: i64 = 0,
    forced_drop: i64 = 0,
}

struct DrainResult {
    ok:            bool = false,
    rc:            i64  = 0,
    phase:         i64  = 0,
    inflight:      i64  = 0,
    clean_stop:    bool = false,
    accepting_new: bool = false,
}

inline fn new_server(inflight: i64) -> ServerDrain {
    var inf = inflight;
    if inf < 0 { inf = 0; }
    return ServerDrain { phase: 0, inflight: inf, .. };
}

inline fn graceful_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_drain_arguments"; }
    if rc == 2 { return "server_already_stopped"; }
    return "unknown_graceful_error";
}

inline fn begin_drain(srv: ServerDrain&, now_ms: i64, timeout_ms: i64) -> bool {
    if srv.phase != 0 || now_ms < 0 || timeout_ms <= 0 { return false; }
    srv.phase = 1;
    srv.deadline_ms = now_ms + timeout_ms;
    if srv.inflight == 0 { srv.phase = 2; }
    return true;
}

inline fn drain_requests(srv: ServerDrain&, completed_now: i64, now_ms: i64) -> DrainResult {
    if completed_now < 0 || now_ms < 0 || completed_now > srv.inflight {
        return DrainResult { ok: false, rc: 1, phase: srv.phase, inflight: srv.inflight, .. };
    }
    if srv.phase == 2 {
        return DrainResult { ok: false, rc: 2, phase: 2, inflight: srv.inflight, .. };
    }
    srv.inflight -= completed_now;
    let timed_out = srv.phase == 1 && now_ms >= srv.deadline_ms;
    let np = web_graceful_core::next_phase(srv.phase, srv.inflight, timed_out);
    if np == 2 && srv.inflight > 0 {
        srv.forced_drop = srv.inflight;
    }
    srv.phase = np;
    return DrainResult {
        ok:            true,
        rc:            0,
        phase:         srv.phase,
        inflight:      srv.inflight,
        clean_stop:    srv.phase == 2 && srv.forced_drop == 0,
        accepting_new: srv.phase == 0,
    };
}
