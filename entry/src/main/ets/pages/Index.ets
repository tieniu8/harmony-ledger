import { RecordCard } from '../components/RecordCard';
import {
  ALL_CATEGORY,
  CATEGORIES,
  CategoryStat,
  categoryStats,
  currentMonth,
  filterByCategory,
  formatMoney,
  LedgerRecord,
  MonthSummary,
  monthSummary,
  RecordType,
} from '../model/Ledger';
import { ledgerService } from '../service/LedgerService';

@Entry
@Component
struct Index {
  @State records: LedgerRecord[] = [];
  @State filterCategory: string = ALL_CATEGORY;
  @State formType: RecordType = 'expense';
  @State formCategory: string = '餐饮';
  @State formAmount: string = '';
  @State formNote: string = '';
  @State formError: string = '';

  aboutToAppear(): void {
    this.records = ledgerService.load();
  }

  private summary(): MonthSummary {
    return monthSummary(this.records, currentMonth());
  }

  private expenseStats(): CategoryStat[] {
    return categoryStats(this.records, currentMonth(), 'expense');
  }

  private visibleRecords(): LedgerRecord[] {
    return filterByCategory(this.records, this.filterCategory);
  }

  private submit(): void {
    const amount = parseFloat(this.formAmount);
    if (isNaN(amount) || amount <= 0) {
      this.formError = '请输入大于 0 的金额';
      return;
    }
    this.formError = '';
    this.records = ledgerService.add(this.formType, this.formCategory, amount, this.formNote.trim());
    this.formAmount = '';
    this.formNote = '';
  }

  @Builder
  chip(label: string, selected: boolean, onTap: () => void) {
    Text(label)
      .fontSize(13)
      .fontColor(selected ? '#FFFFFF' : '#1A1A1A')
      .backgroundColor(selected ? '#C0392B' : '#F3F4F6')
      .borderRadius(16)
      .padding({ left: 14, right: 14, top: 6, bottom: 6 })
      .margin({ right: 8 })
      .onClick(onTap)
  }

  build() {
    Scroll() {
      Column() {
        // 标题
        Text('简账 · 极简记账')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1A1A1A')
          .width('100%')
        Text('记一笔，算清这个月。数据只存在本机。')
          .fontSize(13)
          .fontColor('#6B7280')
          .width('100%')
          .margin({ top: 4, bottom: 16 })

        // 本月汇总
        Column() {
          Text(`${this.summary().month} 本月结余`)
            .fontSize(13)
            .fontColor('#6B7280')
          Text(`¥${formatMoney(this.summary().balance)}`)
            .fontSize(32)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1A1A1A')
            .margin({ top: 4 })
          Row() {
            Text(`收入 ¥${formatMoney(this.summary().income)}`)
              .fontSize(14)
              .fontColor('#C0392B')
              .layoutWeight(1)
            Text(`支出 ¥${formatMoney(this.summary().expense)}`)
              .fontSize(14)
              .fontColor('#1A1A1A')
          }
          .width('100%')
          .margin({ top: 8 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(16)
        .backgroundColor('#FFFFFF')
        .borderRadius(16)

        // 分类占比（本月支出）
        Text('本月支出分类占比')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1A1A1A')
          .width('100%')
          .margin({ top: 20, bottom: 8 })
        if (this.expenseStats().length === 0) {
          Text('本月暂无支出记录')
            .fontSize(13)
            .fontColor('#6B7280')
            .width('100%')
        }
        ForEach(this.expenseStats(), (stat: CategoryStat) => {
          Row() {
            Text(stat.category)
              .fontSize(13)
              .fontColor('#1A1A1A')
              .width(48)
            Stack() {
              Row()
                .width(`${Math.max(stat.percent, 2)}%`)
                .height(8)
                .backgroundColor('#C0392B')
                .borderRadius(4)
            }
            .layoutWeight(1)
            .height(8)
            .backgroundColor('#F3F4F6')
            .borderRadius(4)
            Text(`${stat.percent}% · ¥${formatMoney(stat.amount)}`)
              .fontSize(12)
              .fontColor('#6B7280')
              .margin({ left: 10 })
          }
          .width('100%')
          .margin({ bottom: 8 })
        }, (stat: CategoryStat) => stat.category)

        // 新增一笔
        Text('新增一笔')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1A1A1A')
          .width('100%')
          .margin({ top: 16, bottom: 8 })
        Row() {
          this.chip('支出', this.formType === 'expense', () => {
            this.formType = 'expense';
          })
          this.chip('收入', this.formType === 'income', () => {
            this.formType = 'income';
          })
        }
        .width('100%')
        Row() {
          ForEach(CATEGORIES, (cat: string) => {
            this.chip(cat, this.formCategory === cat, () => {
              this.formCategory = cat;
            })
          }, (cat: string) => cat)
        }
        .width('100%')
        .margin({ top: 10 })
        Row() {
          TextInput({ placeholder: '金额，如 36.50', text: this.formAmount })
            .type(InputType.Number)
            .layoutWeight(1)
            .backgroundColor('#FFFFFF')
            .borderRadius(10)
            .onChange((value: string) => {
              this.formAmount = value;
            })
          TextInput({ placeholder: '备注（可选）', text: this.formNote })
            .layoutWeight(1)
            .backgroundColor('#FFFFFF')
            .borderRadius(10)
            .margin({ left: 10 })
            .onChange((value: string) => {
              this.formNote = value;
            })
        }
        .width('100%')
        .margin({ top: 10 })
        if (this.formError.length > 0) {
          Text(this.formError)
            .fontSize(12)
            .fontColor('#C0392B')
            .width('100%')
            .margin({ top: 6 })
        }
        Button('记一笔')
          .width('100%')
          .height(44)
          .backgroundColor('#C0392B')
          .fontColor('#FFFFFF')
          .borderRadius(12)
          .margin({ top: 12 })
          .onClick(() => {
            this.submit();
          })

        // 分类筛选 + 列表
        Text('账目记录')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1A1A1A')
          .width('100%')
          .margin({ top: 20, bottom: 8 })
        Row() {
          this.chip(ALL_CATEGORY, this.filterCategory === ALL_CATEGORY, () => {
            this.filterCategory = ALL_CATEGORY;
          })
          ForEach(CATEGORIES, (cat: string) => {
            this.chip(cat, this.filterCategory === cat, () => {
              this.filterCategory = cat;
            })
          }, (cat: string) => `filter-${cat}`)
        }
        .width('100%')
        .margin({ bottom: 10 })
        if (this.visibleRecords().length === 0) {
          Text('暂无记录')
            .fontSize(13)
            .fontColor('#6B7280')
            .width('100%')
        }
        ForEach(this.visibleRecords(), (record: LedgerRecord) => {
          RecordCard({
            record: record,
            onDelete: (id: string) => {
              this.records = ledgerService.remove(id);
            },
          })
            .margin({ bottom: 8 })
        }, (record: LedgerRecord) => record.id)
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FAFAFA')
  }
}
