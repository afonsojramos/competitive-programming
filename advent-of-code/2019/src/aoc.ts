import { solve as day1 } from "./day01";
import { solve as day2 } from "./day02";
import { solve as day3 } from "./day03";
import { readPuzzleFile } from "./utils";

const solvers = new Map<string, (input: string) => [number, number | undefined]>([
  ["1", day1],
  ["2", day2],
  ["3", day3],
]);

const [day, path, ...extra] = process.argv.slice(2);
const solve = solvers.get(day);
if (!solve || !path || extra.length) {
  console.error("Usage: npm start -- <1|2|3> <input-file>");
  process.exitCode = 1;
} else {
  try {
    const [part1, part2] = solve(readPuzzleFile(path));
    console.log("Part 1:", part1);
    console.log("Part 2:", part2 === undefined ? "no matching noun and verb" : part2);
  } catch (error) {
    console.error(error instanceof Error ? error.message : error);
    process.exitCode = 1;
  }
}
