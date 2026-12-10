import { readFileSync } from "fs";
import { join } from "path";

export function readPuzzleFile(path: string): string {
  return readFileSync(path, "utf8").replace(/\r\n/g, "\n");
}

export function readInput(day: string): string {
  return readPuzzleFile(join(__dirname, "..", "inputs", `day${day}.txt`));
}
