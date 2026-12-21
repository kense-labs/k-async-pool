# async_pool API

Namespace: `async_pool`

## Types

- `struct Pool` — Bounded concurrency task pool (capacity 64).

## Functions

- `reset(p: Pool&, limit: i64)` — Reset pool state with a new concurrency limit.
- `pool_diagnostic(p: Pool&) -> const u8[:]` — Return diagnostic string if limit is invalid or pool is full, else `""`.
- `submit_task(p: Pool&, value: i64) -> i64` — Enqueue a task with input `value`, returning task ID or `-1`.
- `claim(p: Pool&) -> i64` — Claim the next queued task if `active < limit`, returning task ID or `-1`.
- `finish(p: Pool&, id: i64, value: i64, cancel: bool) -> bool` — Mark task `id` completed with `value` or cancelled.
- `pending_count(p: Pool&) -> i64` — Return the number of queued tasks.
- `completed_count(p: Pool&) -> i64` — Return the number of completed tasks.
- `result_of(p: Pool&, id: i64) -> i64, bool` — Read the output value of a completed task.
- `cancel_all(p: Pool&) -> i64` — Cancel all queued and active tasks, returning the count cancelled.
