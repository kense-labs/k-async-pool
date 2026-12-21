namespace async_pool;

import std;
import tasks;

struct Pool { limit: i64, n: i64 = 0, active: i64 = 0, state: u8[64] = [0; 64], input: i64[64] = [0; 64], output: i64[64] = [0; 64] }

inline fn reset(p: Pool&, limit: i64) {
    p.limit = limit;
    p.n = 0;
    p.active = 0;
}

inline fn pool_diagnostic(p: Pool&) -> const u8[:] {
    if p.limit < 1 || p.limit > 64 { return "invalid limit"; }
    if p.n >= 64 { return "full"; }
    return "";
}

inline fn submit_task(p: Pool&, value: i64) -> i64 {
    if pool_diagnostic(p).len != 0 { return -1; }
    let id = p.n & 63;
    p.state[id] = 0;
    p.input[id] = value;
    p.output[id] = 0;
    p.n += 1;
    return id;
}

inline fn claim(p: Pool&) -> i64 {
    if p.active >= p.limit { return -1; }
    for i in p.n {
        let ii = i & 63;
        if p.state[ii] == 0 {
            p.active += 1;
            p.state[ii] = 1;
            return ii;
        }
    }
    return -1;
}

inline fn finish(p: Pool&, id: i64, value: i64, cancel: bool) -> bool {
    if id < 0 || id >= p.n || id >= 64 || p.state[id] > 1 || (!cancel && p.state[id] == 0) { return false; }
    if p.state[id] == 1 { p.active -= 1; }
    p.state[id] = if cancel { 3 } else { 2 };
    if !cancel { p.output[id] = value; }
    return true;
}

inline fn pending_count(p: Pool&) -> i64 {
    var c = 0;
    for i in p.n {
        if p.state[i & 63] == 0 { c += 1; }
    }
    return c;
}

inline fn completed_count(p: Pool&) -> i64 {
    var c = 0;
    for i in p.n {
        if p.state[i & 63] == 2 { c += 1; }
    }
    return c;
}

inline fn result_of(p: Pool&, id: i64) -> i64, bool {
    if id < 0 || id >= p.n || id >= 64 || p.state[id] != 2 { return 0, false; }
    return p.output[id], true;
}

inline fn cancel_all(p: Pool&) -> i64 {
    var c = 0;
    for i in p.n {
        let ii = i & 63;
        if p.state[ii] <= 1 {
            if p.state[ii] == 1 { p.active -= 1; }
            p.state[ii] = 3;
            c += 1;
        }
    }
    return c;
}
