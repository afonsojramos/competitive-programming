import { readInput } from "./utils";

const moduleFuel = (m: number) => Math.max(Math.floor(m / 3) - 2, 0);

const completeModuleFuel = (m: number): number => {
  const f = moduleFuel(m);
  if (f > 0) {
    return f + completeModuleFuel(f);
  }
  return 0;
};

export function solve(input: string): [number, number] {
  const masses = input.trim().split("\n").map(line => {
    const mass = Number(line);
    if (!/^\d+$/.test(line) || !Number.isSafeInteger(mass)) {
      throw new Error("Expected one integer mass per line.");
    }
    return mass;
  });
  return [
    masses.reduce((sum, mass) => sum + moduleFuel(mass), 0),
    masses.reduce((sum, mass) => sum + completeModuleFuel(mass), 0),
  ];
}

if (require.main === module) {
  const [part1, part2] = solve(readInput("01"));
  console.log("Part 1: " + part1);
  console.log("Part 2: " + part2);
}
