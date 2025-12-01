import fs from "node:fs/promises";
import path from "node:path";
import { part1 } from "./part1";
import { part2 } from "./part2";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));

export const day1 = {
  run: async () => {
    const input = await fs.readFile(
      path.resolve(__dirname, "./input.txt"),
      "utf-8"
    );

    console.group("Day 1");

    console.log("Part 1: ", await part1(input));
    console.log("Part 2: ", await part2(input));

    console.groupEnd();
  },
};
