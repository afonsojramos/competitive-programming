import { strict as assert } from "assert";
import { solve as day1 } from "./day01";
import { solve as day2 } from "./day02";
import { solve as day3 } from "./day03";

assert.deepEqual(day1("12\n14\n1969\n100756"), [34241, 51316]);
assert.deepEqual(day2("1,0,0,0,99,0,0,0,0,0,0,0,19690718"), [19690720, 1202]);
assert.throws(() => day2("0,0,0,0"), /Invalid Intcode program/);
assert.deepEqual(day3("R8,U5,L5,D3\nU7,R6,D4,L4"), [6, 30]);
assert.deepEqual(day3("R2,U1\nU1,R2,D1,L1,L1,R1,R1,U1"), [1, 6]);
assert.deepEqual(day3("R1,L1\nU1,D1,R1"), [1, 4]);
