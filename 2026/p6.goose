import std;

fn main() {
    const file = str(embed_file("input.txt"));
    const file = file.trim();

    var nodes: Node[>..] = [];
    for line in file.split("\n") {
        const key, val, _ = line.split_once('-');
        const key = parse_int(key);

        const vals = val.split(',');
        const vals = vals.map() { it => parse_int(it) };

        const idx = nodes.find_index() { it.key == key };
        if idx == -1 {
            var conns = [0, 0, 0, 0];
            conns = merge(conns, vals);
            nodes.push(Node { key, conns });
        } else {
            nodes[idx].connections = merge(nodes[idx].connections, vals);
        }

        for v in vals {
            const idx = nodes.find_index() { it.key == v };
            if idx == -1 {
                nodes.push(Node { v, [key, 0, 0, 0] });
            } else {
                nodes[idx].connections = merge(nodes[idx].connections, [key]);
            }
        }
    }

    // find all corners
    var corners = [];
    for c in nodes {
        guard (c.connections.count() { it == 0 } == 2);
        corners.push(c.key);
    }

    var distances0 = [];
    for n in nodes {
        distances0.push([n.key, nodes.distances(corners[0], n.key)]);
    }
    var distances1 = [];
    for n in nodes {
        distances1.push([n.key, nodes.distances(corners[1], n.key)]);
    }
    var distances2 = [];
    for n in nodes {
        distances2.push([n.key, nodes.distances(corners[2], n.key)]);
    }
    var distances3 = [];
    for n in nodes {
        distances3.push([n.key, nodes.distances(corners[3], n.key)]);
    }

    for d in distances0 {
        guard distances1.contains(d);
        guard distances2.contains(d);
        guard distances3.contains(d);
        print("part 1: ", d[0]);
    }

    // https://www.reddit.com/r/adventofcode/comments/1ye4t2n/2026_day_06_part_2_gps_didnt_work_so_i_recruited/

    const target = 2026;
    const p1 = Point { key: 1, x: 47, y: 30, r: nodes.distances(1, target) };
    const p2 = Point { key: 2, x: 29, y: 59, r: nodes.distances(2, target) };
    const p3 = Point { key: 3, x: 56, y: 35, r: nodes.distances(3, target) };
    // const p1 = Point { key: 1, x: 11, y: 20, r: nodes.distances(1, target) };
    // const p2 = Point { key: 2, x: 10, y: 22, r: nodes.distances(2, target) };
    // const p3 = Point { key: 3, x: 12, y: 20, r: nodes.distances(3, target) };
    var candidates: Point[>..] = [p1, p2, p3];
    var next = 4;

    var ans = [0, 0];
    loop {
        for &c in candidates {
            c.r = nodes.distances(c.key, target);
        }
        const outputs = triangulate(candidates);
        if outputs.len == 1 {
            ans = outputs[0];
            break;
        }

        loop {
            for &c in candidates {
                c.r = nodes.distances(c.key, next);
            }
            const outputs = triangulate(candidates);
            if outputs.len == 1 {
                candidates.push(Point {
                    key: next,
                    x:   outputs[0][0],
                    y:   outputs[0][1],
                    r:   nodes.distances(next, target),
                });
                break;
            }
            next++;
        }
    }

    print("part 2: ", ans);
}

struct Point {
    key: i64,
    x:   i64,
    y:   i64,
    r:   i64,
}

struct Node {
    key:         i64,
    connections: i64[4],
    distance:    i64 = (1 << 63) - 1,
}

fn triangulate(candidates) {
    var outputs: i64[2][>..] = [];
    var points = [];

    for p in candidates {
        var ps: i64[2][>..] = [];
        for x in 0..p.r + 1 {
            for y in 0..p.r + 1 {
                guard x + y == p.r;

                ps.push([p.x + x, p.y + y]);
                ps.push([p.x - x, p.y + y]);
                ps.push([p.x + x, p.y - y]);
                ps.push([p.x - x, p.y - y]);
            }
        }
        ps.sort() { a, b => if a[0] == b[0] { a[1] > b[1] } else { a[0] > b[0] } };
        ps.dedup();
        points.append(ps);
    }

    for p in points {
        guard (points.count() { it == p }) == candidates.len;
        guard !outputs.contains(p);
        outputs.push(p);
    }

    outputs
}

// https://en.wikipedia.org/wiki/Dijkstra%27s_algorithm
fn distances(connections, start, end) {
    let unvisited = copy(connections);
    const idx = unvisited.find_index() { it.key == start };
    unvisited[idx].distance = 0;
    var distance = 0;

    loop {
        if unvisited.len == 0 { break }
        const current_idx = unvisited.min_by() { it.distance };
        const current = unvisited[current_idx];
        if current.key == end {
            distance = current.distance;
            break;
        }
        for node in current.connections {
            guard node != 0;
            guard (unvisited.any() { it.key == node });
            const idx = unvisited.find_index() { it.key == node };
            if unvisited[idx].distance > current.distance + 1 {
                unvisited[idx].distance = current.distance + 1;
            }
        }
        unvisited.remove_at(current_idx);
    }

    distance
}

fn merge(left, right) {
    assert(right.len <= 4);
    assert(left.count() { it == 0 } >= right.len);

    var idx = 0;
    let merged = [0, 0, 0, 0];
    for l in left {
        guard l != 0 else { break }
        merged[idx] = l;
        idx++;
    }
    for r in right {
        merged[idx] = r;
        idx++;
    }
    merged
}
