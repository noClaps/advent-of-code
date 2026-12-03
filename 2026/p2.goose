import std;

fn main() {
    let file = str(embed_file("input.txt"));
    let chars = file.trim();

    let steps = "roygbv";
    var i = 0;
    var prev = i;
    var total = 0;
    for c in chars {
        i++;
        while steps[i % 6] != c {
            i++;
        }
        total += i - prev;
        prev = i;
    }
    print("part 1: ", total);

    chars.sort() { a, b =>
        let a = match a {
            'r' => 6,
            'o' => 1,
            'y' => 2,
            'g' => 3,
            'b' => 4,
            'v' => 5,
            _ => return
        };
        let b = match b {
            'r' => 6,
            'o' => 1,
            'y' => 2,
            'g' => 3,
            'b' => 4,
            'v' => 5,
            _ => return
        };
        a > b
    }
    var i = 0;
    var prev = i;
    var total = 0;
    for c in chars {
        i++;
        while steps[i % 6] != c {
            i++;
        }
        total += i - prev;
        prev = i;
    }
    print("part 2: ", total)
}
