import { Direction, Lock, Rotation } from "../../../lib/lock";

export const part2 = async (input: string): Promise<number> => {
  const rotations = input.split("\n").map((line) => Rotation.from(line));

  const lock = rotations.reduce(
    (lock, rotation) => lock.apply(rotation),
    new Lock(100, 50)
  );

  return lock.log.reduce((total, l) => total + l.timesPassedThroughZero, 0);
};
