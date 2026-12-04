import std;

fn main() {
    let file = str(embed_file("input.txt"));
    let file = file.trim();

    var total = 0;
    for line in file.split('\n') {
        if !line.contains('?') {
            total += fast_path(line);
            continue;
        }
        let q_count = line.count() { it == '?' };
        var min = 99999;
        for i in 0..pow(6, q_count) {
            let b6 = base_6(i);
            let new_line = replace_qs(line, b6);
            let fp = fast_path(new_line);
            if fp == 1 {
                min = 1;
                break;
            }
            if fp < min {
                min = fp;
            }
        }

        total += min;
    }
    print("part 1: ", total);

    var line = [];
    for l in file.split("\n") {
        line.append(l);
    }
    var ans = 0;
    var pat_len = 1;
    var pat = line[0..pat_len];
    var j = 0;
    loop {
        if j >= line.len {
            pat_len++;
            pat = line[0..pat_len];
            j = 0;
            continue;
        }

        let merged, ok = merge(line, pat);
        if !ok {
            pat_len++;
            pat = line[0..pat_len];
            j = 0;
            continue;
        }

        pat.copy_from(merged[..pat.len]);

        if check(line, pat) { break }

        j += pat.len;
    }
    print("part 2: ", pat_len);
}

fn check(line, pat) {
    if (pat.all() { it == '?' }) { return false }
    for c, i in line {
        if c == '?' { continue }
        if pat[i % pat.len] == '?' { continue }
        if c != pat[i % pat.len] { return false }
    }
    true
}
fn merge(lhs, rhs) {
    var len = min(lhs.len, rhs.len);
    var combined: u8[>..] = [];
    for i in 0..len {
        if lhs[i] == rhs[i] { combined.push(lhs[i]); continue }
        if lhs[i] == '?' { combined.push(rhs[i]); continue }
        if rhs[i] == '?' { combined.push(lhs[i]); continue }
        return combined, false
    }
    if lhs.len > rhs.len {
        combined.append(lhs[len..])
    } else if rhs.len > lhs.len {
        combined.append(rhs[len..])
    }
    assert(combined.len == max(lhs.len, rhs.len));
    return combined, true
}

fn base_6(n) {
    var hits = [];
    var n = n;
    while n >= 6 {
        hits.push(n % 6);
        n /= 6;
    }
    hits.push(n);
    hits
}

fn replace_qs(line: u8[>..], b6) {
    const chars = "roygbv";
    var i = 0;
    var new_line = copy(line);
    for c, j in line {
        guard c == '?' else {
            new_line[j] = c;
            continue;
        };
        new_line[j] = chars[if i < b6.len { b6[i] } else { 0 }];
        i++;
    }
    new_line
}

fn pow(b, p) {
    var total = 1;
    for _ in 0..p {
        total *= b;
    }
    total
}

fn fast_path(line) {
    var i = 1;
    while i < line.len {
        var j = 0;
        let pat = line[0..i];
        var done = true;
        while j < line.len {
            if !pat.starts_with(line[j..min(j + i, line.len)]) { done = false; break }
            j += i;
        }
        if done { break }
        i++;
    }

    line[0..i].len
}
