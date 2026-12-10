use std::collections::HashSet;
use std::num::ParseIntError;

#[aoc_generator(day1)]
pub fn input_generator(input: &str) -> Result<Vec<u32>, ParseIntError> {
    input
        .lines()
        .map(str::trim)
        .filter(|line| !line.is_empty())
        .map(str::parse)
        .collect()
}

fn pair_product(entries: &[u32], target: u32) -> Option<u32> {
    let mut seen = HashSet::new();
    for &entry in entries {
        if let Some(other) = target.checked_sub(entry) {
            if seen.contains(&other) {
                return Some(entry * other);
            }
            seen.insert(entry);
        }
    }
    None
}

#[aoc(day1, part1)]
pub fn solve_part_01(entries: &[u32]) -> u32 {
    pair_product(entries, 2020).unwrap_or(0)
}

#[aoc(day1, part2)]
pub fn solve_part_02(entries: &[u32]) -> u32 {
    for (i, &entry) in entries.iter().enumerate() {
        if let Some(target) = 2020_u32.checked_sub(entry) {
            // Search the suffix so all three expenses come from different rows.
            if let Some(pair) = pair_product(&entries[i + 1..], target) {
                return entry * pair;
            }
        }
    }
    0
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn uses_distinct_rows_even_when_values_match() {
        assert_eq!(solve_part_01(&[1010]), 0);
        assert_eq!(solve_part_01(&[1010, 1010]), 1_020_100);
        assert_eq!(solve_part_02(&[500, 1020]), 0);
        assert_eq!(solve_part_02(&[u32::MAX, 500, 1020, 500]), 255_000_000);
    }
}
