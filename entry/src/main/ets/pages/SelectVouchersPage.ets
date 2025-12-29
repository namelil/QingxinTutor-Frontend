import { Voucher, WalletService } from "ets/utils/WalletService";
import { PromptAction } from "@kit.ArkUI";
import { OrderService } from "ets/utils/OrderService";

@Builder
export function SelectVouchersPageBuilder() {
  SelectVouchersPage();
}

@Component
struct SelectVouchersPage {
  private pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();

  @State orderId:number=0;
  @State vouchers: Voucher[] = [];
  @State selectedIds: number[] = [];
  @State isLoading: boolean = true;

  aboutToAppear() {
    this.loadVouchers();
  }

  private isExpired(expireTime: string): boolean {
    const now = new Date();
    const expire = new Date(expireTime);
    return now > expire;
  }

  private async loadVouchers() {
    this.isLoading = true;
    try {
      const res = await WalletService.getVouchers();
      if (res?.code === 1 && Array.isArray(res.data)) {
        // 只保留未过期的（双重保险）
        this.vouchers = res.data.filter(v => !this.isExpired(v.expireTime));
      }
    } catch (err) {
      console.error('Failed to load vouchers', err);
      this.promptAction.showToast({ message: '加载代金券失败', duration: 2000 });
    } finally {
      this.isLoading = false;
    }
  }
  private formatDateTime(isoStr: string): string {
    try {
      const d = new Date(isoStr);
      return `${d.getFullYear()}-${String(d.getMonth()
        + 1).padStart(2, '0')}-${String(d.getDate()
      ).padStart(2, '0')} ${String(d.getHours()
      ).padStart(2, '0')}:${String(d.getMinutes()
      ).padStart(2, '0')}`;
    } catch {
      return isoStr;
    }
  }

  private getTotalSelectedAmount(): number {
    return this.selectedIds
      .map(id => this.vouchers.find(v => v.id === id)?.amount || 0)
      .reduce((sum, a) => sum + a, 0);
  }

  build() {
    NavDestination() {
      Column() {
        // 顶部状态栏：已选金额
        Row() {
          Text('选择代金券')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1)

          Text(`已选: ¥${this.getTotalSelectedAmount().toFixed(2)}`)
            .fontSize(16)
            .fontColor('#e74c3c')
            .margin({ right: 16 })
        }
        .width('100%')
        .height(50)
        .padding({ left: 16, right: 16 })
        .backgroundColor('#f8f9fa')

        // 内容区域
        if (this.isLoading) {
          Text('加载中...')
            .fontSize(16)
            .margin(20)
        } else if (this.vouchers.length === 0) {
          Column() {
            Text('暂无可用代金券')
              .fontSize(16)
              .fontColor('#95a5a6')
              .margin({ top: 60 })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List({ space: 12 }) {
            ForEach(this.vouchers, (voucher: Voucher) => {
              ListItem() {
                Row() {
                  Checkbox({
                    name: voucher.id.toString(),
                  })
                    .select(this.selectedIds.includes(voucher.id))
                    .onChange((isChecked: boolean) => {
                      if (isChecked) {
                        this.selectedIds = [...this.selectedIds, voucher.id];
                      } else {
                        this.selectedIds = this.selectedIds.filter(id => id !== voucher.id);
                      }
                    })

                  Column() {
                    Text(`¥${voucher.amount}`)
                      .fontSize(18)
                      .fontWeight(FontWeight.Bold)
                      .fontColor('#2c3e50')
                    Text(`有效期至 ${this.formatDateTime(voucher.expireTime)}`)
                      .fontSize(13)
                      .fontColor('#7f8c8d')
                      .margin({ top: 4 })
                  }
                  .layoutWeight(1)
                  .margin({ left: 12 })
                }
                .width('100%')
                .height(60)
                .padding({ left: 12, right: 12 })
                .backgroundColor('#f8f9fa')
                .borderRadius(10)
              }
            }, (voucher: Voucher) => voucher.id.toString());
          }
          .layoutWeight(1)
          .width('100%')
          .padding({ left: 16, right: 16, top: 16 })
        }

        // 底部确认按钮
        Button('确定')
          .width('90%')
          .height(50)
          .fontSize(18)
          .backgroundColor('#e74c3c')
          .fontColor('#ffffff')
          .margin({ bottom: 20 })
          .onClick(async () => {
            try {
              this.promptAction.showToast({ message: '正在支付...', duration: 1000 });

              const result = await OrderService.payOrder(this.orderId, this.selectedIds);
              if (result && result.code === 1) {
                this.promptAction.showToast({ message: '支付成功', duration: 2000 });
                setTimeout(() => {
                  this.pathStack.pop();
                  this.pathStack.replacePathByName("OrderDetailPage", {id: this.orderId}, false);
                }, 1000);
              } else {
                this.promptAction.showToast({ message: '支付失败 ' +　result?.message, duration: 2000 });
              }
            } catch (error) {
              console.error('支付异常:', error);
              this.promptAction.showToast({ message: '网络错误，请重试', duration: 2000 });
            }
          })
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#f8f9fa')
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
      const params:number= context.pathInfo.param as number;
      if (params) {
        this.orderId = params;
      }
    })
  }
}