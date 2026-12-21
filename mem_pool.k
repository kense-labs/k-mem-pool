namespace mem_pool;

import std;
import .internal.mem_pool_core;

struct BufferLease {
    ok:   bool = false,
    rc:   i64  = 0,
    slot: i64  = -1,
    gen:  i64  = 0,
    size: i64  = 0,
}

struct BufferPool {
    cap:        i64     = 8,
    block_size: i64     = 64,
    used:       i64     = 0,
    peak:       i64     = 0,
    in_use:     i64[16] = [0; 16],
    gens:       i64[16] = [0; 16],
}

inline fn pool_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid pool config or buffer size"; }
    if rc == 2 { return "buffer pool exhausted"; }
    return "double free or stale buffer lease";
}

inline fn take_buffer(p: BufferPool&, size: i64) -> BufferLease {
    if p.cap <= 0 || p.cap > 16 || p.block_size <= 0 {
        return BufferLease { ok: false, rc: 1, .. };
    }
    if size <= 0 || size > p.block_size {
        return BufferLease { ok: false, rc: 1, .. };
    }
    let idx = mem_pool_core::find_free_slot(p.in_use[..], p.cap);
    if idx < 0 {
        return BufferLease { ok: false, rc: 2, .. };
    }
    p.in_use[(idx) & 15] = 1;
    p.gens[(idx) & 15] += 1;
    p.used += 1;
    p.peak = max(p.peak, p.used);
    return BufferLease { ok: true, rc: 0, slot: idx, gen: p.gens[(idx) & 15], size: size };
}

inline fn return_buffer(p: BufferPool&, lease: BufferLease) -> i64 {
    if lease.slot < 0 || lease.slot >= p.cap || p.in_use[(lease.slot) & 15] == 0 || p.gens[(lease.slot) & 15] != lease.gen {
        return 3;
    }
    p.in_use[(lease.slot) & 15] = 0;
    p.used -= 1;
    return 0;
}
