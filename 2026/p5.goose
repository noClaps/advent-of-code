import std;

fn main() {
    const file = str(embed_file("input.txt"));
    const file = file.trim();
    let buttons = file.words();
    for &b in buttons { b = b[1..b.len - 1]; }

    var numerics = [];
    for b in buttons {
        if ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"].contains(b) {
            numerics.push(b);
        }
    }

    var outputs: i64[>..] = [];
    var current: u8[>..]  = "0";

    for b1 in buttons {
        apply_button(current, b1);
        const prev1 = copy(current);
        for b2 in buttons {
            apply_button(current, b2);
            const prev2 = copy(current);
            for b3 in buttons {
                apply_button(current, b3);
                const out = parse_int(current);
                if !outputs.contains(out) {
                    outputs.push(out);
                }
                current = copy(prev2);
            }
            current = copy(prev1);
        }
        current = "0";
    }
    print("part 1: ", outputs.sum());

    var bs = [];
    for it in buttons {
        if it == "bksp" { bs.push(Instruction.Backspace) }
        else if it == "oct" { bs.push(Instruction.Octal) }
        else if it[0] == '*' { bs.push(Instruction.Multiply { by: it[1] - '0' }) }
        else if it[0] == '/' { bs.push(Instruction.Divide { by: it[1] - '0' }) }
        else if it.contains('>') { bs.push(Instruction.Switch { from: it[0] - '0', to: it[it.len - 1] - '0' }) }
        else { bs.push(Instruction.Digit { d: it[0] - '0' }) }
    }
    var found: i64[>..] = [0];
    loop {
        const prev_len = found.len;
        for current in found {
            for b in bs {
                const out = apply_button_2(current, b);
                if !found.contains(out) {
                    found.push(out);
                }
            }
        }

        if found.len == prev_len { break }
    }
    // tysm https://www.reddit.com/r/adventofcode/s/kHaouUYSDq
    print("part 2: ", found.sum());
}

enum Instruction {
    Digit { d: i64 },
    Multiply { by: i64 },
    Divide { by: i64 },
    Switch { from: i64, to: i64 },
    Octal,
    Backspace,
}

fn pow(base, exp) {
    var out = 1;
    for i in 0..exp {
        out *= base;
    }
    out
}

fn apply_button(current: u8[>..]&, button) {
    if button == "bksp" {
        if current.len == 1 {
            current = "0";
            return
        }
        let old = copy(current);
        current = old[..old.len - 1];
        return;
    }
    if button == "oct" {
        if current == "0" { return }
        let i = parse_int(current);
        current.clear();
        format_int(current, i, 8);
        return;
    }
    if button.starts_with("*") {
        if current == "0" { return }
        let i = parse_digit(button[1], 10);
        let c = parse_int(current);
        current.clear();
        format_int(current, c * i);
        return;
    }
    if button.starts_with("/") {
        if current == "0" { return }
        let i = parse_digit(button[1], 10);
        let c = parse_int(current);
        current.clear();
        format_int(current, c / i);
        return;
    }
    if button.contains('>') {
        let start = button[0..1];
        let end = button[button.len - 1..button.len];
        let old = copy(current);
        current.clear();
        format_replaced(current, old, start, end);
        return;
    }
    let i = parse_digit(button[0], 10);
    if current == "0" {
        current.clear();
    }
    format_int(current, i);
}

fn apply_button_2(current, button) {
    match button {
        Backspace => current / 10,
        Octal => if current < 4096 { current.to_base(8) } else { current },
        Multiply m => if current * m.by < 10000 { current * m.by } else { current },
        Divide d => current / d.by, // cant divide and get a larger number
        Switch s => current.replace(s.from, s.to), // substitutes in place, no change in size
        Digit d => if current < 1000 { current * 10 + d.d } else { current },
    }
}

fn to_base(n, b) {
    if b == 10 { return n };
    guard n > 0 else { return 0 }
    var out = 0;
    var i = 0;
    var n = n;
    while n > 0 {
        out += pow(10, i) * (n % b);
        n /= b;
        i++;
    }
    out
}

fn replace(n, old, new) {
    var out = 0;
    var i = 0;
    var n = n;
    while n > 0 {
        let rem = if n % 10 == old { new } else { n % 10 };
        out += pow(10, i) * rem;
        n /= 10;
        i++;
    }
    out
}

fn contains_digit(n, d) {
    var n = n;
    while n > 0 {
        if n % 10 == d { return true }
        n /= 10;
    }
    false
}
