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
        break;
    }

    // idk how to do part 2
}

struct Node {
    key:         i64,
    connections: i64[4],
    distance:    i64 = (1 << 63) - 1,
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
