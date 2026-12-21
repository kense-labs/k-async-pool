import tasks;
import std;
import async_pool from "..";
import os;
async fn job(x: i64, ms: i64) -> i64 { let _ = await delay_ms(ms); return x; }

async fn main() {
    var p = async_pool::Pool { 2, .. };
    for i in 3 { assert(async_pool::submit_task(p, i + 1) == i); }
    assert(async_pool::pending_count(p) == 3 && async_pool::completed_count(p) == 0);
    let a = async_pool::claim(p); let b = async_pool::claim(p);
    assert(async_pool::claim(p) == -1 && async_pool::pending_count(p) == 1);
    let x, y = await tasks::join2(job(p.input[a], 2), job(p.input[b], 1));
    assert(async_pool::finish(p, b, y, false) && async_pool::finish(p, a, x, false) && async_pool::finish(p, 2, 0, true));
    assert(!async_pool::finish(p, 2, 1, false) && p.active == 0 && async_pool::claim(p) == -1);
    let r1, ok1 = async_pool::result_of(p, 1);
    let r2, ok2 = async_pool::result_of(p, 2);
    assert(ok1 && r1 == 2 && !ok2 && async_pool::completed_count(p) == 2 && async_pool::pending_count(p) == 0);

    async_pool::reset(p, 2);
    let _ = async_pool::submit_task(p, 10);
    let _ = async_pool::submit_task(p, 20);
    let _ = async_pool::claim(p);
    assert(async_pool::cancel_all(p) == 2 && p.active == 0 && async_pool::pending_count(p) == 0);
    print("E2E OK");
}
