import std;
import mem_pool from "..";

fn main() {
    var p = mem_pool::BufferPool { cap: 2, block_size: 32, .. };
    let b1 = mem_pool::take_buffer(p, 16);
    let b2 = mem_pool::take_buffer(p, 32);
    assert(b1.ok && b2.ok && p.used == 2 && p.peak == 2);
    let full = mem_pool::take_buffer(p, 8);
    assert(!full.ok && full.rc == 2);
    assert(mem_pool::pool_diagnostic(full.rc) == "buffer pool exhausted");

    assert(mem_pool::return_buffer(p, b1) == 0);
    assert(mem_pool::return_buffer(p, b1) == 3);
    assert(mem_pool::pool_diagnostic(3) == "double free or stale buffer lease");

    var p2 = mem_pool::BufferPool { cap: 1, block_size: 16, .. };
    let z = mem_pool::take_buffer(p2, 0);
    assert(!z.ok && z.rc == 1);
    var bad_p = mem_pool::BufferPool { cap: 0, block_size: 16, .. };
    let e1 = mem_pool::take_buffer(bad_p, 8);
    assert(!e1.ok && e1.rc == 1);
    print("E2E OK");
}
