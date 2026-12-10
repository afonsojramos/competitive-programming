use aoc_2020::day01;
use std::{env, error::Error, fs, path::Path, process, time::Instant};

fn main() {
    if let Err(error) = run() {
        eprintln!("{}", error);
        process::exit(1);
    }
}

fn run() -> Result<(), Box<dyn Error>> {
    let args: Vec<_> = env::args_os().skip(1).collect();
    let (path, timed) = match args.as_slice() {
        [] => (Path::new("inputs/day01.txt"), true),
        [day, file] if day == "1" => (Path::new(file), false),
        _ => return Err("Usage: cargo run -- 1 <input-file>".into()),
    };
    let input = fs::read_to_string(path).map_err(|err| format!("{}: {}", path.display(), err))?;
    let start = Instant::now();
    let entries =
        day01::input_generator(&input).map_err(|err| format!("{}: {}", path.display(), err))?;
    let parse_time = start.elapsed();

    if timed {
        println!("Advent of code 2020");
    }
    let parts: [fn(&[u32]) -> u32; 2] = [day01::solve_part_01, day01::solve_part_02];
    for (index, solve) in parts.iter().enumerate() {
        let start = Instant::now();
        let answer = solve(&entries);
        let part = index + 1;
        if timed {
            println!(
                "Day 1 - Part {}: {}\n\tgenerator: {:?},\n\trunner: {:?}\n",
                part,
                answer,
                parse_time,
                start.elapsed()
            );
        } else {
            println!("Part {}: {}", part, answer);
        }
    }
    Ok(())
}
