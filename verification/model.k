import std;
import async_pool from "..";
import os;
async fn job(x: i64, ms: i64) -> i64 { let _ = await delay_ms(ms); return x; }

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    for i in 32 { let limit = i / 8 + 1; var p = async_pool::Pool { limit, .. };
        for j in i % 8 { async_pool::submit_task(p, j); }
        for j in 8 { let x = async_pool::claim(p); let n = min(limit, i % 8);
            law(8 * i + j, j < n, x >= 0, p.active == min(n, j + 1) && (x < 0 || x == j)); }
        for j in min(limit, i % 8) { assert(async_pool::finish(p, j, j, false) && !async_pool::finish(p, j, j, true)); } }
}
