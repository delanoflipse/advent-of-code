use std::fs::read_to_string;

use chumsky::{prelude::*, text::newline};

fn parser<'a>() -> impl Parser<'a, &'a str, Vec<Vec<i32>>> {
    let number = text::int(10).map(|s: &str| s.parse::<i32>().unwrap());
    let vector_line = number.separated_by(just(',')).collect::<Vec<_>>();
    vector_line.separated_by(newline()).collect::<Vec<_>>()
}

fn vec_distance_squared(v1: &Vec<i32>, v2: &Vec<i32>) -> i64 {
    let sum_of_squares: i64 = v1
        .iter()
        .zip(v2.iter())
        .map(|(a, b)| {
            let diff = (*a as i64) - (*b as i64);
            diff * diff
        })
        .sum();
    sum_of_squares
}

fn main() {
    let input_string = read_to_string("./resources/input.txt").unwrap();
    // let input_string = read_to_string("./resources/test.txt").unwrap();
    let vectors = parser().parse(&input_string).unwrap();
    // star1(&vectors, 10, 3);
    star1(&vectors, 1000, 3);

    star2(&vectors);
}

fn get_sorted_links(vectors: &Vec<Vec<i32>>) -> Vec<(&Vec<i32>, &Vec<i32>, i64)> {
    let mut links = vectors
        .iter()
        .enumerate()
        .flat_map(|(i, v1)| {
            vectors
                .iter()
                .enumerate()
                .filter(move |(j, _)| *j > i)
                .map(move |(_, v2)| (v1, v2, vec_distance_squared(v1, v2)))
        })
        .collect::<Vec<_>>();
    links.sort_by(|a, b| a.2.cmp(&b.2));
    links
}

fn star1(vectors: &Vec<Vec<i32>>, take_n_shortest: usize, take_n_largest_sets: usize) {
    let links = get_sorted_links(vectors);

    let mut connected_sets: std::collections::HashMap<i32, Vec<&Vec<i32>>> =
        std::collections::HashMap::new();
    let mut vec_to_set_lookup: std::collections::HashMap<&Vec<i32>, i32> =
        std::collections::HashMap::new();

    let mut counter = 0;
    for (v1, v2, _) in links.iter().take(take_n_shortest) {
        let v1_set = vec_to_set_lookup.get(v1);
        let v2_set = vec_to_set_lookup.get(v2);

        if v1_set.is_some() && v2_set.is_some() {
            // Merge the two sets into the set of v1
            let v1_set_idx = *v1_set.unwrap();
            let v2_set_idx = *v2_set.unwrap();

            if v1_set_idx == v2_set_idx {
                continue; // Already in the same set
            }

            let v2_vectors = connected_sets.remove(&v2_set_idx).unwrap();
            let v1_vectors = connected_sets.get_mut(&v1_set_idx).unwrap();
            for v in v2_vectors {
                vec_to_set_lookup.insert(v, v1_set_idx);
                v1_vectors.push(v);
            }
        } else if v1_set.is_none() && v2_set.is_none() {
            // Both vectors are not in any set, create a new set
            // with the linked vectors
            let new_set = vec![*v1, *v2];
            counter += 1;
            let idx = counter;
            connected_sets.insert(idx, new_set);
            vec_to_set_lookup.insert(*v1, idx);
            vec_to_set_lookup.insert(*v2, idx);
        } else if v1_set.is_some() && v2_set.is_none() {
            // Add v2 to v1's set
            let set_idx = *v1_set.unwrap();
            connected_sets.get_mut(&set_idx).unwrap().push(v2);
            vec_to_set_lookup.insert(v2, set_idx);
        } else if v2_set.is_some() && v1_set.is_none() {
            // Add v1 to v2's set
            let set_idx = *v2_set.unwrap();
            connected_sets.get_mut(&set_idx).unwrap().push(v1);
            vec_to_set_lookup.insert(v1, set_idx);
        }
    }

    let mut connected_sets_sizes = connected_sets
        .iter()
        .map(|(_, v)| v.len())
        .collect::<Vec<_>>();

    connected_sets_sizes.sort_by(|a, b| b.cmp(a));

    let output = connected_sets_sizes
        .iter()
        .take(take_n_largest_sets)
        .fold(1, |acc, &x| acc * x);
    println!("Star 1: {}", output);
}

fn star2(vectors: &Vec<Vec<i32>>) {
    let links = get_sorted_links(vectors);

    let mut connected_set = std::collections::HashSet::new();
    let connected_size = vectors.len();

    for (v1, v2, _) in links.iter() {
        connected_set.insert(*v1);
        connected_set.insert(*v2);

        if connected_set.len() >= connected_size {
            println!("Star 2: All vectors connected.");
            let answer = v1[0] as i64 * v2[0] as i64;
            println!("Star 2 answer: {}", answer);
            break;
        }
    }
}
