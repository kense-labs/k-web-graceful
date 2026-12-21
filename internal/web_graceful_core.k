namespace web_graceful_core;
import std;

// Phase: 0=RUNNING, 1=DRAINING, 2=STOPPED
inline fn next_phase(phase: i64, inflight: i64, timed_out: bool) -> i64 {
    if phase == 2 { return 2; }
    if phase == 1 && (inflight == 0 || timed_out) { return 2; }
    return phase;
}
