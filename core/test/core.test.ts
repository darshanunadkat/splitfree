import { describe, expect, it } from "vitest";
import { allocate, computeShares, computeBalances, simplifyDebts } from "../src";

const sum = (xs: number[]) => xs.reduce((a, b) => a + b, 0);

describe("allocate", () => {
  it("splits evenly and keeps every cent", () => {
    expect(allocate(1000, [1, 1, 1])).toEqual([334, 333, 333]);
  });
  it("handles negative totals (refunds)", () => {
    expect(allocate(-1000, [1, 1, 1])).toEqual([-334, -333, -333]);
  });
  it("always sums to the total", () => {
    for (let t = 0; t < 500; t += 7) {
      expect(sum(allocate(t, [3, 1, 2.5, 0]))).toBe(t);
    }
  });
  it("rejects fractional cents and zero weights", () => {
    expect(() => allocate(10.5, [1])).toThrow();
    expect(() => allocate(100, [0, 0])).toThrow();
  });
});

describe("computeShares", () => {
  it("equal split ignores duplicate members", () => {
    expect(computeShares(900, { kind: "equal", members: ["a", "b", "b", "c"] })).toEqual({
      a: 300, b: 300, c: 300,
    });
  });
  it("exact split must add up", () => {
    expect(computeShares(500, { kind: "exact", amounts: { a: 200, b: 300 } })).toEqual({ a: 200, b: 300 });
    expect(() => computeShares(500, { kind: "exact", amounts: { a: 200, b: 200 } })).toThrow(/add up/);
  });
  it("percent split must total 100", () => {
    expect(computeShares(1000, { kind: "percent", percents: { a: 50, b: 30, c: 20 } })).toEqual({
      a: 500, b: 300, c: 200,
    });
    expect(() => computeShares(1000, { kind: "percent", percents: { a: 50 } })).toThrow(/100/);
  });
  it("shares split is proportional", () => {
    expect(computeShares(1000, { kind: "shares", shares: { a: 2, b: 1, c: 1 } })).toEqual({
      a: 500, b: 250, c: 250,
    });
  });
});

describe("balances and simplification", () => {
  const expenses = [
    { id: "e1", paidBy: "ana", amount: 9000, rule: { kind: "equal" as const, members: ["ana", "ben", "cy"] } },
    { id: "e2", paidBy: "ben", amount: 3000, rule: { kind: "equal" as const, members: ["ana", "ben", "cy"] } },
  ];

  it("balances sum to zero", () => {
    const b = computeBalances(expenses);
    expect(b).toEqual({ ana: 5000, ben: -1000, cy: -4000 });
    expect(sum(Object.values(b))).toBe(0);
  });

  it("settlements reduce what is owed", () => {
    const b = computeBalances(expenses, [{ from: "cy", to: "ana", amount: 4000 }]);
    expect(b).toEqual({ ana: 1000, ben: -1000, cy: 0 });
  });

  it("simplifies to at most n - 1 payments that settle everyone", () => {
    const b = computeBalances(expenses);
    const t = simplifyDebts(b);
    expect(t).toEqual([
      { from: "cy", to: "ana", amount: 4000 },
      { from: "ben", to: "ana", amount: 1000 },
    ]);
    const after = { ...b };
    for (const x of t) {
      after[x.from] += x.amount;
      after[x.to] -= x.amount;
    }
    expect(Object.values(after).every((v) => v === 0)).toBe(true);
  });

  it("random groups always settle with n - 1 payments or fewer", () => {
    let seed = 42;
    const rand = () => ((seed = (seed * 1103515245 + 12345) % 2 ** 31) / 2 ** 31);
    for (let run = 0; run < 200; run++) {
      const people = ["a", "b", "c", "d", "e", "f"].slice(0, 2 + Math.floor(rand() * 5));
      const ex = Array.from({ length: 1 + Math.floor(rand() * 8) }, (_, i) => ({
        id: `x${i}`,
        paidBy: people[Math.floor(rand() * people.length)],
        amount: 1 + Math.floor(rand() * 50000),
        rule: { kind: "equal" as const, members: people },
      }));
      const b = computeBalances(ex);
      const t = simplifyDebts(b);
      const nonZero = Object.values(b).filter((v) => v !== 0).length;
      expect(t.length).toBeLessThanOrEqual(Math.max(0, nonZero - 1));
      const after = { ...b };
      for (const x of t) {
        after[x.from] += x.amount;
        after[x.to] -= x.amount;
      }
      expect(Object.values(after).every((v) => v === 0)).toBe(true);
    }
  });

  it("rejects balances that do not sum to zero", () => {
    expect(() => simplifyDebts({ a: 100, b: -50 })).toThrow(/zero/);
  });
});
