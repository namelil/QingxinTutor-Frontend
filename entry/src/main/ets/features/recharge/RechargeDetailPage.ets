import { RechargeRecord, WalletService } from "ets/utils/WalletService";

@Builder
export function RechargeDetailPageBuilder() {
  RechargeDetailPage();
}

@Component
struct RechargeDetailPage {
  private pathStack: NavPathStack = new NavPathStack();
  @State record: RechargeRecord | null = null;


  build() {
    NavDestination() {
      Column() {
        Text(`¥ ${this.record?.amount.toFixed(2) || '0.00'}`)
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333')
          .margin({ top: 20, bottom: 16 })
          .padding({ left: 20 })

        Column() {
          this.renderItem('充值金额', `¥ ${this.record?.amount.toFixed(2)}`);
          this.renderItem('订单状态', this.getStateText(this.record!.state));
          this.renderItem('创建时间', this.formatDateTime(this.record!.createTime));
          if (this.record?.completeTime) {
            this.renderItem('完成时间', this.formatDateTime(this.record.completeTime));
          }
          this.renderItem('订单号', this.record!.outTradeNo);
        }
        .padding({left:4,right:4})
        .border({radius:10})
      }
      .width('100%')
      .backgroundColor('#f5f5f5')
    }
    .title('充值详情')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
      const params:RechargeRecord= context.pathInfo.param as RechargeRecord;
      if (params) {
        this.record = params;
      }
    })
  }
  @Builder
  renderItem(key: string, value: string): void {
    Row() {
      Text(key)
        .fontSize(16)
        .fontColor('#666')
        .size({width: 120})
        .textAlign(TextAlign.Start)

      Text(value)
        .fontSize(16)
        .fontColor('#333')
        .layoutWeight(2)
    }
    .width('100%')
    .padding({ top: 30, left: 15, right:15 })
    .backgroundColor('#fff')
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
      return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')} ${String(date.getHours()).padStart(2, '0')}:${String(date.getMinutes()).padStart(2, '0')}`;
    } catch {
      return isoStr;
    }
  }
}