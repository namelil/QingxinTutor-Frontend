import { get } from 'ets/utils/api';
import { Voucher, WalletService } from 'ets/utils/WalletService';
import { PromptAction } from '@kit.ArkUI';

@Builder
export function VoucherPageBuilder() {
  VoucherPage();
}

@Component
struct VoucherPage {
  private pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();

  @State vouchers: Voucher[] = [];
  @State isLoading: boolean = true;
  @State error: string | null = null;

  aboutToAppear() {
    this.loadVouchers();
  }

  private async loadVouchers() {
    this.isLoading = true;
    this.error = null;
    try {
      const response =await WalletService.getVouchers();
      if (response?.code === 1 && Array.isArray(response.data)) {
        this.vouchers = response.data;
      } else {
        this.error = response?.message || '获取代金券失败';
      }
    } catch (err) {
      console.error('Failed to load vouchers:', err);
      this.error = '网络错误，请重试';
      this.promptAction.showToast({ message: this.error, duration: 2000 });
    } finally {
      this.isLoading = false;
    }
  }

  // 判断是否已过期
  private isExpired(expireTime: string): boolean {
    const now = new Date();
    const expire = new Date(expireTime);
    return now > expire;
  }

  // 格式化时间为 "YYYY-MM-DD HH:mm"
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

  build() {
    NavDestination() {
      Column() {
        if (this.isLoading) {
          Text('加载中...')
            .fontSize(16)
            .margin(20)
        } else if (this.error) {
          Column() {
            Text(`加载失败: ${this.error}`)
              .fontSize(16)
              .fontColor('#e74c3c')
              .margin(20)
            Button('重试')
              .onClick(() => this.loadVouchers())
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
        } else if (this.vouchers.length === 0) {
          Column() {
            Text('暂无可用代金券')
              .fontSize(16)
              .fontColor('#95a5a6')
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .margin({ top: 60 })
        } else {
          // 代金券列表
          List({ space: 16 }) {
            ForEach(this.vouchers, (voucher: Voucher) => {
              ListItem() {
                this.voucherItem(voucher);
              }
            }, (voucher: Voucher) => voucher.id.toString());
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16 })
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#f8f9fa')
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
    .title('我的代金券') // 可选：设置页面标题（如果支持）
  }

  @Builder
  voucherItem(voucher: Voucher) {
    Row() {
      Column() {
        Text(`¥${voucher.amount}`)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.isExpired(voucher.expireTime)?'#999' : '#2e7d32')
        Text('代金券')
          .fontSize(12)
          .fontColor(this.isExpired(voucher.expireTime)?'#999' : '#2e7d32')
          .margin({ top: 4 })
      }
      .width(100)
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor(this.isExpired(voucher.expireTime) ? '#e0e0e0' : '#c8e6c9')
      .borderRadius(8)

      // 信息区域
      Column() {
        Text(`有效期至：${this.formatDateTime(voucher.expireTime)}`)
          .fontSize(15)
          .fontColor(this.isExpired(voucher.expireTime) ? '#95a5a6' : '#7f8c8d')
        if (this.isExpired(voucher.expireTime)) {
          Text('已过期')
            .fontSize(12)
            .fontColor('#f44336')
            .margin({ top: 6 })
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 16 })
    }
    .width('100%')
    .height(80)
    .border({radius:12})
    .backgroundColor('#f8f9fa')
    .padding({ left: 12, right: 12 })
  }
}