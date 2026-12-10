import { assertCents, type Cents } from "./money";
import { computeShares, type MemberId, type SplitRule } from "./splits";

export interface Expense {
  id: string;
  paidBy: MemberId;
  amount: Cents;
  rule: SplitRule;
}

export interface Settlement {
  from: MemberId; // who paid the money back
  to: MemberId; // who received it
  amount: Cents;
}

/**
 * Net balance per member, in one currency. Positive = the group owes them;
 * negative = they owe the group. Balances always sum to zero.
 * Balances are derived, never stored.
 */
export function computeBalances(
  expenses: Expense[],
  settlements: Settlement[] = [],
): Record<MemberId, Cents> {
  const bal: Record<MemberId, Cents> = {};
  const add = (id: MemberId, v: Cents) => (bal[id] = (bal[id] ?? 0) + v);

  for (const e of expenses) {
    add(e.paidBy, e.amount);
    const shares = computeShares(e.amount, e.rule);
    for (const [id, owed] of Object.entries(shares)) add(id, -owed);
  }
  for (const s of settlements) {
    assertCents(s.amount, "settlement amount");
    if (s.amount <= 0) throw new Error("settlement amount must be positive");
    add(s.from, s.amount);
    add(s.to, -s.amount);
  }
  return bal;
}
