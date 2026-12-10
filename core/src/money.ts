/**
 * Money is always an integer number of minor units (cents) plus an ISO 4217
 * currency code. Never use floating point for amounts.
 */
export type Cents = number;

export function assertCents(value: number, label = "amount"): asserts value is Cents {
  if (!Number.isSafeInteger(value)) {
    throw new Error(`${label} must be a whole number of cents, got ${value}`);
  }
}

/**
 * Split `total` into parts proportional to `weights`, so the parts always add
 * up to `total` exactly. Leftover cents go to the largest remainders first,
 * and ties go to the earlier entry, so results are deterministic.
 */
export function allocate(total: Cents, weights: number[]): Cents[] {
  assertCents(total, "total");
  if (weights.length === 0) throw new Error("need at least one weight");
  if (weights.some((w) => !(w >= 0) || !Number.isFinite(w))) {
    throw new Error("weights must be finite and non-negative");
  }
  const sum = weights.reduce((a, b) => a + b, 0);
  if (sum <= 0) throw new Error("weights must not all be zero");

  const sign = total < 0 ? -1 : 1;
  const abs = Math.abs(total);
  const exact = weights.map((w) => (abs * w) / sum);
  const parts = exact.map((x) => Math.floor(x));
  let left = abs - parts.reduce((a, b) => a + b, 0);

  const order = exact
    .map((x, i) => ({ i, rem: x - Math.floor(x) }))
    .sort((a, b) => b.rem - a.rem || a.i - b.i);
  for (let k = 0; left > 0; k = (k + 1) % order.length, left--) {
    parts[order[k].i] += 1;
  }
  return parts.map((p) => p * sign);
}
