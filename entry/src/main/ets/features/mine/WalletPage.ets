import { ApiResult, get, postRequest } from "ets/utils/api";
import { RechargeInputDialog } from 'ets/features/recharge/RechargeInputDialog';
import { WalletService } from "ets/utils/WalletService"; // 假设你把 UserService 放这里
import { WalletInfo, RechargeRecord } from "ets/utils/WalletService";;

@Builder
export function WalletPageBuilder() {
  WalletPage();
}

@Component
struct WalletPage {
  private pathStack: NavPathStack = new NavPathStack();
  private dialogController: CustomDialogController | null = null;
  @State wallet: WalletInfo | null = null;
  @State isLoading: boolean = true;
  @State showRechargeDialog: boolean = false;
  @State rechargeAmount: string = '';

  aboutToAppear() {
    this.loadData();
  }
  async loadData() {
    this.isLoading = true;
    try {
      const walletRes = await WalletService.getWallet();
      if (walletRes?.code === 1) {
        this.wallet = walletRes.data;
      }
    } catch (e) {
      console.error('Failed to load wallet data', e);
    } finally {
      this.isLoading = false;
    }
  }
  async handleRecharge() {
    const amountNum = parseFloat(this.rechargeAmount);
    if (isNaN(amountNum) || amountNum <= 0) {
      // 可用 prompt.showToast 提示
      return;
    }

    const res = await WalletService.recharge(amountNum);
    if (res?.code === 1) {
      // 充值请求成功（注意：只是创建订单，不一定支付完成）
      this.showRechargeDialog = false;
      this.rechargeAmount = '';
      // 刷新数据
      this.loadData();
      // TODO: 后续可跳转到 H5 支付页（根据返回的 outTradeNo）
    } else {
      // 失败提示
      console.error('Recharge failed:', res?.message);
    }
  }

  build() {
    NavDestination() {
      Column() {
        if (this.isLoading) {
          Text('加载中...')
            .fontSize(16)
            .margin(20)
        } else if (this.wallet) {
          // 余额区域
          Column() {
            Text(`¥ ${this.wallet.balance.toFixed(2)}`)
              .fontSize(32)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2c3e50')
            Text(`积分: ${this.wallet.points}`)
              .fontSize(16)
              .fontColor('#7f8c8d')
              .margin({ top: 8 })
          }
          .width('100%')
          .padding(20)
          .backgroundColor('#f8f9fa')
          .borderRadius(12)
          .margin({ bottom: 20 })

          // 充值按钮
          Button('充值')
            .width('80%')
            .height(48)
            .fontSize(18)
            .onClick(() => {
              this.rechargeAmount = ''; // 清空上次输入
              this.dialogController = new CustomDialogController({
                builder: RechargeInputDialog({
                  rechargeAmount: $rechargeAmount
                }),
                alignment: DialogAlignment.Center
              });
              this.dialogController.open();
            })

          Button('充值记录')
            .width('80%')
            .height(48)
            .fontSize(16)
            .margin({ top: 16 })
            .backgroundColor('#f8f9fa')
            .fontColor('#2c3e50')
            .border({
              width: 1,
              color: '#ddd',
              style: BorderStyle.Solid
            })
            .onClick(() => {
              this.pathStack.pushPathByName('RechargeRecordsPage',null,false);
            })
        } else {
          Text('加载失败，请重试')
            .fontSize(16)
            .fontColor('#e74c3c')
        }
      }
      .width('100%')
      .height('100%')
      .padding({ top: 20 })
      .backgroundColor('#f8f9fa')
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
      return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')} ${String(date.getHours()).padStart(2, '0')}:${String(date.getMinutes()).padStart(2, '0')}`;
    } catch {
      return isoStr;
    }
  }
}


