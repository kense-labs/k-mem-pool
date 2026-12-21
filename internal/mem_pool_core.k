namespace mem_pool_core;

import std;

inline fn find_free_slot(in_use: const i64[:], cap: i64) -> i64 {
    for i in 0..cap {
        if in_use[(i) & 15] == 0 {
            return i;
        }
    }
    return -1;
}
