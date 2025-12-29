import { RechargeRecord, WalletService } from "ets/utils/WalletService";

@Builder
export function RechargeRecordsPageBuilder() {
  RechargeRecordsPage();
}

@Component
struct RechargeRecordsPage {
  private pathStack: NavPathStack = new NavPathStack();
  @State records: RechargeRecord[] = [];
  @State isLoading: boolean = true;

  aboutToAppear() {
    this.loadRecords();
  }
  async loadRecords() {
    this.isLoading = true;
    const records = await WalletService.getRechargeRecords();
    if (records?.code === 1) {
      this.records = records.data;
    }
    this.isLoading = false;
  }
  build() {
    NavDestination() {
      Column() {
        if (this.isLoading) {
          Text('加载中...').fontSize(16).margin(20)
        } else if (this.records.length === 0) {
          Text('暂无充值记录').fontSize(16).fontColor('#999').margin(20)
        } else {
          List({ space: 12 }) {
            ForEach(this.records, (item: RechargeRecord) => {
              ListItem() {
                Row() {
                  Column() {
                    Text(`¥ ${item.amount.toFixed(2)}`)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                    Text(this.formatDateTime(item.createTime))
                      .fontSize(12)
                      .fontColor('#999')
                  }
                  .layoutWeight(1)

                  Text(this.getStateText(item.state))
                    .fontSize(12)
                    .padding({left:4})
                    .backgroundColor(this.getStateColor(item.state))
                    .fontColor('#fff')
                    .borderRadius(10)
                }
                .width('100%')
                .padding(12)
                .backgroundColor('#fff')
                .borderRadius(8)
              }
              .onClick(() => {
                this.pathStack.pushPathByName('RechargeDetailPage',item,false);
              })
            })
          }
          .layoutWeight(1)
          .margin({ top: 16 })
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#f5f5f5')
      .padding({ top: 10 })
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
  getStateText(state: string): string {
    switch (state) {
      case 'SUCCESS': return '成功';
      case 'PENDING': return '处理中';
      case 'FAILED': return '失败';
      default: return state;
    }
  }

  getStateColor(state: string): ResourceColor {
    switch (state) {
      case 'SUCCESS': return '#4CAF50';
      case 'PENDING': return '#FF9800';
      case 'FAILED': return '#F44336';
      default: return '#9E9E9E';
    }
  }

  formatDateTime(isoStr: string): string {
    try {
      const date = new Date(isoStr);
      return (
        date.getFullYear() + '-' +
        String(date.getMonth() + 1).padStart(2, '0') + '-' +
        String(date.getDate()).padStart(2, '0') + ' ' +
        String(date.getHours()).padStart(2, '0') + ':' +
        String(date.getMinutes()).padStart(2, '0')
      );
    } catch {
      return isoStr;
    }
  }
}