import std;

fn main() {
    let file = str(embed_file("input.txt"));
    let lines = file.trim().split("\n");

    var counts: i64[2][>..] = [];
    for line in lines {
        let i, ok = parse_int(line);
        if !ok { continue }

        let idx = counts.find_index() { it => it[0] == i };
        if idx == -1 {
            counts.push([i, 1]);
        } else {
            counts[idx][1]++;
        }
    }

    counts.sort() { x, y => x[1] > y[1] };
    let ans = counts[..3].fold(1) { acc, x => acc * x[0] };
    print("part 1: ", ans);

    let ans = counts[counts.len - 3..].fold(1) { acc, x => acc * x[0] };
    print("part 2: ", ans)
}
