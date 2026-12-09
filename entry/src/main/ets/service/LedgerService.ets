// 简账 · 极简记账 — 本地持久化服务
// 账目只存在本机 AppStorage，不上传、不接后端。
import { DEMO_RECORDS, LedgerRecord, RecordType, sortByDateDesc, today } from '../model/Ledger';

const STORAGE_KEY = 'ledger_records_v1';

class LedgerService {
  private records: LedgerRecord[] = [];
  private loaded: boolean = false;

  load(): LedgerRecord[] {
    if (!this.loaded) {
      const raw = AppStorage.get<string>(STORAGE_KEY);
      if (raw !== undefined && raw.length > 0) {
        try {
          this.records = JSON.parse(raw) as LedgerRecord[];
        } catch (e) {
          this.records = DEMO_RECORDS.slice();
        }
      } else {
        // 首次打开灌入演示账目，之后以用户增删为准
        this.records = DEMO_RECORDS.slice();
        this.persist();
      }
      this.loaded = true;
    }
    return sortByDateDesc(this.records);
  }

  add(type: RecordType, category: string, amount: number, note: string): LedgerRecord[] {
    this.load();
    const record: LedgerRecord = {
      id: `r${Date.now()}`,
      type: type,
      category: category,
      amount: amount,
      note: note.length > 0 ? note : category,
      date: today(),
    };
    this.records.push(record);
    this.persist();
    return sortByDateDesc(this.records);
  }

  remove(id: string): LedgerRecord[] {
    this.load();
    this.records = this.records.filter((r: LedgerRecord) => r.id !== id);
    this.persist();
    return sortByDateDesc(this.records);
  }

  private persist(): void {
    AppStorage.setOrCreate<string>(STORAGE_KEY, JSON.stringify(this.records));
  }
}

export const ledgerService: LedgerService = new LedgerService();
