import std;

fn main() {
    const file = str(embed_file("input.txt"));
    const file = file.trim();
    const lines = file.split('\n');

    var seed: u8[>..] = lines[0]["Seed: ".len..];
    const start = parse_int(lines[1]["Password start: ".len..]);
    const length = parse_int(lines[2]["Password length: ".len..]);
    var step = 1;

    while seed.len < start + length {
        var added: u8[>..] = seed[step - 1..step * 2 - 1];
        added.reverse();
        seed.append(added);
        step++;
    }
    print("part 1: ", seed[start - 1..start + length - 1]);

    const start = start + 100000000000000;
    var seed: u8[>..] = lines[0]["Seed: ".len..];
    var ans = [];
    for i in start..start + length {
        ans.push(seed.char_at(i));
    }
    print("part 2: ", ans);
}

recursive fn char_at(seed: const u8[:], idx: i64) {
    if idx <= seed.len { return seed[idx - 1] }

    const at = idx - seed.len;
    var n = 1;
    while n * (n + 1) / 2 < at { n++; }
    const idx = n + n * (n + 1) / 2 - at;
    return seed.char_at(idx);
}
