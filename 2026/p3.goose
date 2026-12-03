import std;

fn main() {
    let file = str(embed_file("input.txt"));
    let lines = file.trim().split("\n");

    // part 1
    var squares = 0;
    for line, i in lines {
        for char, j in line {
            guard char == '#';
            for c, k in line[j + 1..] {
                guard c == '#';
                guard i + 1 + k < lines.len;
                guard lines[i + 1 + k][j] == '#';
                guard lines[i + 1 + k][j + 1 + k] == '#';
                squares++;
            }
        }
    }
    print("part 1: ", squares);

    // part 2
    var squares = 0;
    var found: i64[2][4][>..] = [];
    for row, y1 in lines {
        for el, x1 in row {
            guard el == '#';

            for row, dy in lines[y1..] {
                for el, dx in row[x1..] {
                    guard dy > 0 || dx > 0;

                    let x2, y2 = x1 + dx, y1 + dy;
                    guard x2 >= 0 && x2 < lines.len && y2 >= 0 && y2 < lines.len && lines[y2][x2] == '#';

                    let x3, y3 = x2 - dy, y2 + dx;
                    guard x3 >= 0 && x3 < lines.len && y3 >= 0 && y3 < lines.len && lines[y3][x3] == '#';

                    let x4, y4 = x3 - dx, y3 - dy;
                    guard x4 >= 0 && x4 < lines.len && y4 >= 0 && y4 < lines.len && lines[y4][x4] == '#';

                    guard x4 + dy == x1 && y4 - dx == y1;

                    var is_found = false;
                    for f in found {
                        guard f.contains([x1, y1]);
                        guard f.contains([x2, y2]);
                        guard f.contains([x3, y3]);
                        guard f.contains([x4, y4]);
                        is_found = true;
                    }

                    guard !is_found;
                    found.push([[x1, y1], [x2, y2], [x3, y3], [x4, y4]]);
                    squares++;
                }
            }
        }
    }

    print("part 2: ", squares);
}
