import { readInput } from "./utils";
import { pipe } from "@arrows/composition";

type Wire = { dir: "R" | "L" | "U" | "D"; dis: number }[];
type Step = [string, number];
type Intersection = [string, number, number];

const directions = { R: [1, 0], L: [-1, 0], U: [0, 1], D: [0, -1] };

function parseWire(line: string): Wire {
  return line.split(",").map(instruction => {
    const dir = instruction[0];
    const distance = instruction.slice(1);
    const dis = Number(distance);
    if (
      (dir !== "R" && dir !== "L" && dir !== "U" && dir !== "D") ||
      !/^\d+$/.test(distance) || !Number.isSafeInteger(dis) || dis < 1
    ) {
      throw new Error("Expected a wire direction followed by a positive distance.");
    }
    return { dir, dis };
  });
}

const getPath = (wire: Wire): Step[] => {
  const path: Step[] = [];
  let x = 0;
  let y = 0;
  for (const { dir, dis } of wire) {
    const [dx, dy] = directions[dir];
    for (let i = 0; i < dis; i++) {
      x += dx;
      y += dy;
      path.push([`${x},${y}`, path.length + 1]);
    }
  }
  return path;
};

const findIntersections = (a: Step[], b: Step[]) => {
  const firstVisit = new Map<string, number>();
  for (const [point, steps] of b) {
    if (!firstVisit.has(point)) firstVisit.set(point, steps);
  }

  const intersections: Intersection[] = [];
  for (const [point, steps] of a) {
    const otherSteps = firstVisit.get(point);
    if (point !== "0,0" && otherSteps !== undefined) {
      intersections.push([point, steps, otherSteps]);
    }
  }
  return intersections;
};

export function solve(input: string): [number, number] {
  const lines = input.trim().split("\n");
  if (lines.length !== 2) throw new Error("Expected two wires.");
  const [a, b] = lines.map(pipe(parseWire, getPath));
  const intersections = findIntersections(a, b);
  if (!intersections.length) throw new Error("The wires do not cross away from the origin.");

  const distance = intersections.reduce((best, [point]) => {
    const [x, y] = point.split(",").map(Number);
    return Math.min(best, Math.abs(x) + Math.abs(y));
  }, Infinity);
  const steps = intersections.reduce(
    (best, [, aSteps, bSteps]) => Math.min(best, aSteps + bSteps),
    Infinity
  );
  return [distance, steps];
}

if (require.main === module) {
  const input = readInput("03");
  console.time("Time");
  const [resultA, resultB] = solve(input);
  console.timeEnd("Time");
  console.log("Solution to part 1:", resultA);
  console.log("Solution to part 2:", resultB);
}
