import tasks;
import std;
import async_pool from "..";
import os;
async fn job(x: i64, ms: i64) -> i64 { let _ = await delay_ms(ms); return x; }

async fn main() {
    var p = async_pool::Pool { 2, .. }; for i in 3 { assert(async_pool::submit_task(p, i + 1) == i); }
    let a = async_pool::claim(p); let b = async_pool::claim(p); assert(async_pool::claim(p) == -1);
    let x, y = await tasks::join2(job(p.input[a], 2), job(p.input[b], 1));
    assert(async_pool::finish(p, b, y, false) && async_pool::finish(p, a, x, false) && async_pool::finish(p, 2, 0, true));
    assert(!async_pool::finish(p, 2, 1, false) && p.active == 0 && p.output[1] == 2 && async_pool::claim(p) == -1);
    print("E2E OK");
}
