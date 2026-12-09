import { formatMoney, LedgerRecord } from '../model/Ledger';

@Component
export struct RecordCard {
  @Prop record: LedgerRecord;
  onDelete: (id: string) => void = () => {};

  build() {
    Row() {
      Column() {
        Text(this.record.category)
          .fontSize(15)
          .fontColor('#1A1A1A')
          .fontWeight(FontWeight.Medium)
        Text(`${this.record.date} · ${this.record.note}`)
          .fontSize(12)
          .fontColor('#6B7280')
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text(`${this.record.type === 'income' ? '+' : '-'}${formatMoney(this.record.amount)}`)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.record.type === 'income' ? '#C0392B' : '#1A1A1A')

      Text('删除')
        .fontSize(12)
        .fontColor('#C0392B')
        .margin({ left: 14 })
        .onClick(() => {
          this.onDelete(this.record.id);
        })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }
}
