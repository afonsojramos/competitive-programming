import { readInput } from "./utils";

const go = (program: number[], noun?: number, verb?: number) => {
  const arr = program.slice();
  if (noun !== undefined) arr[1] = noun;
  if (verb !== undefined) arr[2] = verb;

  for (let i = 0; i < arr.length; i += 4) {
    const opcode = arr[i];
    if (opcode === 99) return arr;
    if (opcode !== 1 && opcode !== 2) return undefined;
    const [left, right, dest] = arr.slice(i + 1, i + 4);
    if (
      arr[left] === undefined ||
      arr[right] === undefined ||
      arr[dest] === undefined
    ) {
      return undefined;
    }
    arr[dest] = opcode === 1 ? arr[left] + arr[right] : arr[left] * arr[right];
  }
  return undefined;
};

const brute = (program: number[], target: number) => {
  for (let i = 0; i < 100; i++) {
    for (let j = 0; j < 100; j++) {
      const result = go(program, i, j);
      if (result && result[0] === target) return 100 * i + j;
    }
  }
  return undefined;
};

function parse(input: string): number[] {
  return input.trim().split(",").map(token => {
    const value = Number(token);
    if (!/^\d+$/.test(token) || !Number.isSafeInteger(value)) {
      throw new Error("Expected a comma-separated Intcode program.");
    }
    return value;
  });
}

export function solve(input: string): [number, number | undefined] {
  const program = parse(input);
  const result = go(program, 12, 2);
  if (!result) throw new Error("Invalid Intcode program for noun 12 and verb 2.");
  return [result[0], brute(program, 19690720)];
}

if (require.main === module) {
  const input = readInput("02");
  console.log(go([1, 0, 0, 0, 99]));
  console.log(go([2, 3, 0, 3, 99]));
  console.log(go([2, 4, 4, 5, 99, 0]));
  console.log(go([1, 1, 1, 4, 99, 5, 6, 0, 99]));
  console.log(brute([1, 0, 0, 0, 99], 2));
  const program = parse(input);
  const restored = go(program, 12, 2);
  if (restored) console.log(brute(program, restored[0]));

  console.time("Time");
  const [resultA, resultB] = solve(input);
  console.timeEnd("Time");
  console.log("Solution to part 1:", resultA);
  console.log("Solution to part 2:", resultB);
}
