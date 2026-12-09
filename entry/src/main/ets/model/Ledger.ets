// 简账 · 极简记账 — 数据模型与纯函数汇总逻辑
// 演示数据为虚构账目，不含任何真实个人财务数据，不接任何后端。

export type RecordType = 'income' | 'expense';

export interface LedgerRecord {
  id: string;
  type: RecordType;
  category: string;
  amount: number; // 元，正数；方向由 type 决定
  note: string;
  date: string; // YYYY-MM-DD
}

export interface MonthSummary {
  month: string; // YYYY-MM
  income: number;
  expense: number;
  balance: number;
}

export interface CategoryStat {
  category: string;
  amount: number;
  percent: number; // 0-100，占该类型总额比例
}

export const CATEGORIES: string[] = ['餐饮', '交通', '购物', '工资', '其他'];
export const ALL_CATEGORY: string = '全部';

export const DEMO_RECORDS: LedgerRecord[] = [
  { id: 'd1', type: 'income', category: '工资', amount: 8500, note: '12 月工资（演示）', date: '2026-12-01' },
  { id: 'd2', type: 'expense', category: '餐饮', amount: 36.5, note: '午餐（演示）', date: '2026-12-02' },
  { id: 'd3', type: 'expense', category: '交通', amount: 12, note: '地铁（演示）', date: '2026-12-02' },
  { id: 'd4', type: 'expense', category: '购物', amount: 199, note: '日用品（演示）', date: '2026-12-03' },
  { id: 'd5', type: 'expense', category: '餐饮', amount: 88, note: '晚餐（演示）', date: '2026-12-04' },
  { id: 'd6', type: 'income', category: '其他', amount: 300, note: '闲置出售（演示）', date: '2026-12-05' },
  { id: 'd7', type: 'expense', category: '交通', amount: 45, note: '打车（演示）', date: '2026-12-06' },
  { id: 'd8', type: 'expense', category: '其他', amount: 60, note: '话费（演示）', date: '2026-12-07' },
];

export function monthOf(date: string): string {
  return date.substring(0, 7);
}

export function currentMonth(): string {
  const now = new Date();
  const m = now.getMonth() + 1;
  return `${now.getFullYear()}-${m < 10 ? '0' : ''}${m}`;
}

export function today(): string {
  const now = new Date();
  const m = now.getMonth() + 1;
  const d = now.getDate();
  return `${now.getFullYear()}-${m < 10 ? '0' : ''}${m}-${d < 10 ? '0' : ''}${d}`;
}

export function filterByCategory(records: LedgerRecord[], category: string): LedgerRecord[] {
  if (category === ALL_CATEGORY) {
    return records;
  }
  return records.filter((r: LedgerRecord) => r.category === category);
}

export function sortByDateDesc(records: LedgerRecord[]): LedgerRecord[] {
  return records.slice().sort((a: LedgerRecord, b: LedgerRecord) => {
    if (a.date === b.date) {
      return b.id.localeCompare(a.id);
    }
    return b.date.localeCompare(a.date);
  });
}

export function monthSummary(records: LedgerRecord[], month: string): MonthSummary {
  let income = 0;
  let expense = 0;
  records.forEach((r: LedgerRecord) => {
    if (monthOf(r.date) === month) {
      if (r.type === 'income') {
        income += r.amount;
      } else {
        expense += r.amount;
      }
    }
  });
  return { month: month, income: income, expense: expense, balance: income - expense };
}

// 某月某类型（收入/支出）的分类占比，按金额降序
export function categoryStats(records: LedgerRecord[], month: string, type: RecordType): CategoryStat[] {
  const totals: Map<string, number> = new Map();
  let sum = 0;
  records.forEach((r: LedgerRecord) => {
    if (monthOf(r.date) === month && r.type === type) {
      totals.set(r.category, (totals.get(r.category) ?? 0) + r.amount);
      sum += r.amount;
    }
  });
  const stats: CategoryStat[] = [];
  totals.forEach((amount: number, category: string) => {
    stats.push({
      category: category,
      amount: amount,
      percent: sum > 0 ? Math.round(amount * 1000 / sum) / 10 : 0,
    });
  });
  return stats.sort((a: CategoryStat, b: CategoryStat) => b.amount - a.amount);
}

export function formatMoney(amount: number): string {
  const fixed = Math.abs(amount).toFixed(2);
  const parts = fixed.split('.');
  let intPart = parts[0];
  let grouped = '';
  while (intPart.length > 3) {
    grouped = ',' + intPart.substring(intPart.length - 3) + grouped;
    intPart = intPart.substring(0, intPart.length - 3);
  }
  return `${amount < 0 ? '-' : ''}${intPart}${grouped}.${parts[1]}`;
}
