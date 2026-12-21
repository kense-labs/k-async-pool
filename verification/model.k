import std;
import async_pool from "..";
import os;
async fn job(x: i64, ms: i64) -> i64 { let _ = await delay_ms(ms); return x; }

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var p = async_pool::Pool { 1, .. };
    for i in 32 {
        let limit = i / 8 + 1;
        async_pool::reset(p, limit);
        let cnt = i % 8;
        for j in cnt { async_pool::submit_task(p, j); }
        let n = min(limit, cnt);
        for j in 8 {
            let x = async_pool::claim(p);
            law(8 * i + j, j < n, x >= 0, p.active == min(n, j + 1) && (x < 0 || x == j));
        }
        assert(async_pool::pending_count(p) == cnt - n);
        for j in n {
            assert(async_pool::finish(p, j, j * 3, false) && !async_pool::finish(p, j, j, true));
            let rv, rok = async_pool::result_of(p, j);
            assert(rok && rv == j * 3);
        }
        assert(async_pool::completed_count(p) == n);
        assert(async_pool::cancel_all(p) == cnt - n);
    }
}
