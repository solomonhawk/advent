export enum Direction {
  CLOCKWISE = "CLOCKWISE",
  COUNTER_CLOCKWISE = "COUNTER_CLOCKWISE",
}

interface RotationLog {
  startingPosition: number;
  rotation: Rotation;
  endingPosition: number;
  timesPassedThroughZero: number;
}

export class Lock {
  log: RotationLog[];

  constructor(public size: number, public position: number) {
    this.log = [];
  }

  apply(rotation: Rotation): Lock {
    const startingPosition = this.position;
    const zeroCount = rotation.zeroCount(this.position, this.size);

    this.position = this.wrapPosition(rotation.apply(this.position));

    this.log.push({
      startingPosition,
      rotation,
      endingPosition: this.position,
      timesPassedThroughZero: zeroCount,
    });

    return this;
  }

  private wrapPosition(position: number) {
    const next = position % this.size;

    if (next < 0) {
      return this.size + next;
    }

    return next;
  }
}

export abstract class Rotation {
  abstract kind: Direction;
  constructor(public amount: number) {}

  abstract apply(position: number): number;

  zeroCount(_startingPosition: number, lockSize: number): number {
    return Math.floor(this.amount / lockSize); // full rotations
  }

  static from(input: string): Rotation {
    const direction = input[0];
    const amount = parseInt(input.slice(1), 10);

    if (direction === "L") {
      return new CounterClockwiseRotation(amount);
    } else if (direction === "R") {
      return new ClockwiseRotation(amount);
    } else {
      throw new Error(`Unrecognized direction "${direction}"`);
    }
  }
}

export class CounterClockwiseRotation extends Rotation {
  kind = Direction.COUNTER_CLOCKWISE;

  apply(position: number) {
    return position - this.amount;
  }

  zeroCount(startingPosition: number, lockSize: number): number {
    const fullRotations = super.zeroCount(startingPosition, lockSize);
    const amountWithoutFullRotations = this.amount - fullRotations * lockSize;

    // turning left goes past 0 or lands on 0
    if (
      startingPosition > 0 &&
      startingPosition - amountWithoutFullRotations <= 0
    ) {
      return fullRotations + 1;
    }

    return fullRotations;
  }
}

export class ClockwiseRotation extends Rotation {
  kind = Direction.CLOCKWISE;

  apply(position: number) {
    return position + this.amount;
  }

  zeroCount(startingPosition: number, lockSize: number): number {
    const fullRotations = super.zeroCount(startingPosition, lockSize);
    const amountWithoutFullRotations = this.amount - fullRotations * lockSize;

    // turning right goes past 0 or lands on 0
    if (
      startingPosition > 0 &&
      startingPosition + amountWithoutFullRotations >= lockSize
    ) {
      return fullRotations + 1;
    }

    return fullRotations;
  }
}
