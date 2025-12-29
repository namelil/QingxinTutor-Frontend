import { PromptAction } from '@kit.ArkUI';
import { OrderService } from 'ets/utils/OrderService';
import { Reservation } from 'ets/utils/ReservationService';

@Component
struct CreateOrderPage {
  private pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();

  @State item: string = '';
  @State quantity: number = 0;
  @State price: string = '';
  @State isLoading: boolean = false;
  @State reservation: Reservation | null = null;
  build() {
    NavDestination() {
      Column() {
        // 订单用途
        Row() {
          Text('用途').width(80).fontColor('#7f8c8d')
          TextInput({text:$$this.item, placeholder: '请输入用途' })
            .onChange(val => this.item = val)
            .layoutWeight(1)
        }
        .padding({ top: 24 })

        Divider().strokeWidth(0.5).color('#eee').margin({ top: 12 })

        // 数量
        Row() {
          Text('数量').width(80).fontColor('#7f8c8d')
          Row() {
            Button('-')
              .width(40).height(36).fontSize(20)
              .backgroundColor('#f0f0f0').fontColor('#333')
              .onClick(() => {
                if (this.quantity > 1) this.quantity--;
              })
            Text(`${this.quantity}`)
              .width(50).textAlign(TextAlign.Center).fontSize(16)
            Button('+')
              .width(40).height(36).fontSize(20)
              .backgroundColor('#f0f0f0').fontColor('#333')
              .onClick(() => {
                this.quantity++;
              })
          }
          .borderRadius(8)
          .layoutWeight(1)
        }
        .padding({ top: 16 })

        Divider().strokeWidth(0.5).color('#eee').margin({ top: 12 })

        // 单价
        Row() {
          Text('单价 (¥)').width(80).fontColor('#7f8c8d')
          TextInput({text:$$this.price, placeholder: '请输入单价' })
            .type(InputType.Normal)
            .onChange((value) => {
              // 允许小数，但限制格式
              let v = value.replace(/[^\d.]/g, '');
              const parts = v.split('.');
              if (parts.length > 2) v = parts[0] + '.' + parts.slice(1).join('');
              if (v.startsWith('.')) v = '0' + v;
              this.price = v;
            })
            .layoutWeight(1)
        }
        .padding({ top: 16 })

        // 提交按钮
        Button(this.isLoading ? '提交中...' : '创建订单')
          .width('90%')
          .height(48)
          .margin({ top: 40 })
          .backgroundColor('#3498db')
          .fontColor('#ffffff')
          .enabled(!this.isLoading)
          .onClick(() => this.handleSubmit())
      }
      .width('100%')
      .backgroundColor('#f8f9fa')
    }
    .title('创建订单')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
      const params:Reservation= context.pathInfo.param as Reservation;
      if (params) {
        this.reservation = params;
      }

    })
  }

  private async handleSubmit() {
    if (!this.item.trim()) {
      this.promptAction.showToast({ message: '请输入订单用途' });
      return;
    }
    const qty = this.quantity;
    const prc = parseFloat(this.price);

    if (isNaN(qty) || qty <= 0) {
      this.promptAction.showToast({ message: '数量必须是大于0的整数' });
      return;
    }
    if (isNaN(prc) || prc <= 0) {
      this.promptAction.showToast({ message: '单价必须是大于0的数字' });
      return;
    }

    const reservationId = this.reservation?.id;
    if (!reservationId) {
      this.promptAction.showToast({ message: '缺少预约信息' });
      return;
    }

    this.isLoading = true;
    try {
      const order = await OrderService.createOrder(reservationId!, this.item.trim(), qty, prc);
      if (order) {
        this.promptAction.showToast({ message: '订单创建成功' });
        setTimeout(() => {
          this.pathStack.pop(); // 返回上一页（预约详情）
        }, 1000);
      } else {
        this.promptAction.showToast({ message: '创建失败，请重试' });
      }
    } catch (err) {
      console.error('Create order error:', err);
      this.promptAction.showToast({ message: '网络错误，请重试' });
    } finally {
      this.isLoading = false;
    }
  }
}

@Builder
export function CreateOrderPageBuilder() {
  CreateOrderPage();
}