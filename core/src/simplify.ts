import type { Cents } from "./money";
import type { MemberId } from "./splits";

export interface Transfer {
  from: MemberId;
  to: MemberId;
  amount: Cents;
}

/**
 * Turn net balances into a short list of payments that settles everyone.
 * Greedy min-cash-flow: repeatedly match the largest debtor with the largest
 * creditor. Uses at most n - 1 transfers for n people with non-zero balances.
 * Deterministic: ties are broken by member id.
 */
export function simplifyDebts(balances: Record<MemberId, Cents>): Transfer[] {
  const total = Object.values(balances).reduce((a, b) => a + b, 0);
  if (total !== 0) throw new Error(`balances must sum to zero, got ${total}`);

  const byAmount = (a: [MemberId, Cents], b: [MemberId, Cents]) =>
    b[1] - a[1] || (a[0] < b[0] ? -1 : a[0] > b[0] ? 1 : 0);

  const creditors = Object.entries(balances).filter(([, v]) => v > 0);
  const debtors = Object.entries(balances)
    .filter(([, v]) => v < 0)
    .map(([id, v]) => [id, -v] as [MemberId, Cents]);

  const out: Transfer[] = [];
  while (creditors.length && debtors.length) {
    creditors.sort(byAmount);
    debtors.sort(byAmount);
    const c = creditors[0];
    const d = debtors[0];
    const amount = Math.min(c[1], d[1]);
    out.push({ from: d[0], to: c[0], amount });
    c[1] -= amount;
    d[1] -= amount;
    if (c[1] === 0) creditors.shift();
    if (d[1] === 0) debtors.shift();
  }
  return out;
}
