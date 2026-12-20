import std;
import mem_pool from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for cap in 1..4 {
        for pre in 0..4 {
            if pre > cap { continue; }
            for req in 0..5 {
                var p = mem_pool::BufferPool { cap: cap, block_size: 32, .. };
                for k in 0..pre {
                    let _ = mem_pool::take_buffer(p, 8);
                }
                let size = if req == 0 { 0 } else if req == 1 { 8 } else if req == 2 { 32 } else if req == 3 { 33 } else { 16 };
                let exp = size > 0 && size <= 32 && pre < cap;
                let res = mem_pool::take_buffer(p, size);
                let post = if exp {
                    res.rc == 0 && p.used == pre + 1 && p.peak >= p.used && mem_pool::return_buffer(p, res) == 0 && mem_pool::return_buffer(p, res) == 3
                } else {
                    res.rc > 0 && p.used == pre
                };
                law(idx, exp, res.ok, post);
                idx += 1;
            }
        }
    }
}
