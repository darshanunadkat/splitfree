import { allocate, assertCents, type Cents } from "./money";

export type MemberId = string;

/** How an expense is divided among members. */
export type SplitRule =
  | { kind: "equal"; members: MemberId[] }
  | { kind: "exact"; amounts: Record<MemberId, Cents> }
  | { kind: "percent"; percents: Record<MemberId, number> }
  | { kind: "shares"; shares: Record<MemberId, number> };

/** Each member's share of one expense, in cents. Always sums to `total`. */
export type Shares = Record<MemberId, Cents>;

export function computeShares(total: Cents, rule: SplitRule): Shares {
  assertCents(total, "total");
  switch (rule.kind) {
    case "equal": {
      const ids = unique(rule.members);
      return zip(ids, allocate(total, ids.map(() => 1)));
    }
    case "exact": {
      const ids = Object.keys(rule.amounts);
      if (ids.length === 0) throw new Error("exact split needs at least one member");
      let sum = 0;
      for (const id of ids) {
        assertCents(rule.amounts[id], `amount for ${id}`);
        sum += rule.amounts[id];
      }
      if (sum !== total) {
        throw new Error(`exact amounts add up to ${sum}, expected ${total}`);
      }
      return { ...rule.amounts };
    }
    case "percent": {
      const ids = Object.keys(rule.percents);
      const pct = ids.map((id) => rule.percents[id]);
      const sum = pct.reduce((a, b) => a + b, 0);
      if (Math.abs(sum - 100) > 1e-9) {
        throw new Error(`percents add up to ${sum}, expected 100`);
      }
      return zip(ids, allocate(total, pct));
    }
    case "shares": {
      const ids = Object.keys(rule.shares);
      return zip(ids, allocate(total, ids.map((id) => rule.shares[id])));
    }
  }
}

function unique(ids: MemberId[]): MemberId[] {
  const out = [...new Set(ids)];
  if (out.length === 0) throw new Error("equal split needs at least one member");
  return out;
}

function zip(ids: MemberId[], amounts: Cents[]): Shares {
  const out: Shares = {};
  ids.forEach((id, i) => (out[id] = amounts[i]));
  return out;
}
