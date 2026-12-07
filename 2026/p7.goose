import std;

fn main() {
    const file = str(embed_file("input.txt"));
    const file = file.trim();

    var lines = file.split('\n');
    const shovel = coords(lines, "SHOVEL");
    print("part 1: ", shovel.x, ",", shovel.y);

    // i dont think part 2 is solvable without a sat solver or something, which
    // i dont have in goose, so im just gonna call it there
}

struct Coords {
    label: const u8[:],
    x:     i64,
    y:     i64,
}

recursive fn coords(lines: (const u8[:])[:], target: u8[:]) {
    const line = lines.find() { it.split_once(' ') == target };
    guard line else { abort("unreachable") };

    const line = line[target.len + 1..];
    if line.starts_with("is at") {
        const line = line["is at".len + 1..];
        const x, y, _ = line.split_once(',');
        const x, y = parse_int(x), parse_int(y);
        return Coords { target, x, y };
    }
    if line.starts_with("is between") {
        const line = line["is between".len + 1..];
        const l, r, _ = line.split_once(" and ");
        const l = coords(lines, l);
        const r = coords(lines, r);
        return Coords { target, (l.x + r.x) / 2, (l.y + r.y) / 2 };
    }
    if line.starts_with("is") {
        const line = line["is".len + 1..];
        const diff, ref, _ = line.split_once(" from ");

        const diff_x, diff_y, _ = diff.split_once(',');
        const diff_x, diff_y = parse_int(diff_x), parse_int(diff_y);
        const ref = coords(lines, ref);
        return Coords { target, ref.x + diff_x, ref.y + diff_y };
    }

    abort("unreachable");
}
