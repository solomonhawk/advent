export const part1 = async (input: string): Promise<number> => {
  const rotations = input.split("\n").map((line) => {
    const direction = line[0];
    const amount = parseInt(line.slice(1), 10);

    return new Rotation(
      direction === "L" ? Direction.COUNTER_CLOCKWISE : Direction.CLOCKWISE,
      amount
    );
  });

  const lock = rotations.reduce(
    (lock, rotation) => lock.apply(rotation),
    new Lock(100, 50)
  );

  return lock.log.filter((p) => p === 0).length;
};

enum Direction {
  CLOCKWISE = "CLOCKWISE",
  COUNTER_CLOCKWISE = "COUNTER_CLOCKWISE",
}

class Lock {
  log: number[];

  constructor(public size: number, public position: number) {
    this.log = [];
    this.position = this.wrapPosition(position);
  }

  apply(rotation: Rotation): Lock {
    if (rotation.direction === Direction.CLOCKWISE) {
      this.position = this.wrapPosition(this.position + rotation.amount);
    } else {
      this.position = this.wrapPosition(this.position - rotation.amount);
    }

    this.log.push(this.position);

    return this;
  }

  private wrapPosition(position: number) {
    return position % this.size;
  }
}

class Rotation {
  constructor(public direction: Direction, public amount: number) {}
}
