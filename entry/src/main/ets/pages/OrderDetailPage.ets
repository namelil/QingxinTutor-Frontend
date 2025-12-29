
import { getRole } from 'ets/utils/StorageUtil';
import { getAppContext } from 'ets/entryability/EntryAbility';
import { PromptAction } from '@kit.ArkUI';
import { Order, OrderState,OrderService } from 'ets/utils/OrderService';

@Builder
export function OrderDetailPageBuilder() {
  OrderDetailPage();
}

const ORDER_STATE_LABELS: Record<OrderState, string> = {
  'PENDING': '待支付',
  'PAID': '已支付',
  'CANCELLED': '已取消'
};

// 订单状态颜色
const ORDER_STATE_COLORS: Record<OrderState, string> = {
  'PENDING': '#FFA500',   // 橙色
  'PAID': '#4CAF50',      // 绿色
  'CANCELLED': '#9E9E9E'  // 灰色
};
@Component
struct OrderDetailPage {
  private pathStack: NavPathStack = new NavPathStack();
  private context = getAppContext();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();

  @State role:string='';
  @State order: Order | null = null;

  aboutToAppear(): void {
    (async () => {
      this.role = await getRole(this.context);
    })();
  }

  build() {
    NavDestination() {
      if (!this.order) {
        Column() {
          Text('订单信息无效')
            .fontSize(16)
            .fontColor('#e74c3c')
            .margin({ top: 100 })
        }
      } else {
        this.buildOrderDetail(this.order);
      }
    }
    .title('订单详情')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
      const params:Order= context.pathInfo.param as Order;
      if (params) {
        this.loadOrder(params.id)
      }
    })

  }

  private async loadOrder(id:number) {
    const data = await OrderService.getOrderById(id); // 获取当前用户所有订单
    if (data !== null) {
      this.order = data;
    } else {
      this.order = null;
    }
  }

  @Builder
  buildOrderDetail(order: Order) {
    Column() {
      // 商品信息
      Row() {
        Text('商品名称').width(100).fontColor('#7f8c8d')
        Text(order.item).layoutWeight(1).fontColor('#2c3e50')
      }.padding(12)

      Divider().strokeWidth(0.5).color('#eee')

      Row() {
        Text('数量').width(100).fontColor('#7f8c8d')
        Text(`${order.quantity}`).layoutWeight(1).fontColor('#2c3e50')
      }.padding(12)

      Divider().strokeWidth(0.5).color('#eee')

      Row() {
        Text('单价').width(100).fontColor('#7f8c8d')
        Text(`¥${order.price.toFixed(2)}`).layoutWeight(1).fontColor('#2c3e50')
      }.padding(12)

      Divider().strokeWidth(0.5).color('#eee')

      Row() {
        Text('总价').width(100).fontColor('#e74c3c')
        Text(`¥${(order.price * order.quantity).toFixed(2)}`).layoutWeight(1).fontColor('#2c3e50')
      }.padding(12)

      Divider().strokeWidth(0.5).color('#eee')

      // 状态
      Row() {
        Text('订单状态').width(100).fontColor('#7f8c8d')
        Text(ORDER_STATE_LABELS[order.state])
          .fontColor(ORDER_STATE_COLORS[order.state])
          .layoutWeight(1)
      }.padding(12)

      Divider().strokeWidth(0.5).color('#eee')

      // 关联预约
      Row() {
        Text('关联预约').width(100).fontColor('#7f8c8d')
        Text(`#${order.reservationId}`).layoutWeight(1).fontColor('#2c3e50')
      }.padding(12)

      Divider().strokeWidth(0.5).color('#eee')

      // 创建时间
      Row() {
        Text('创建时间').width(100).fontColor('#7f8c8d')
        Text(this.formatDateTime(order.createTime)).layoutWeight(1).fontColor('#95a5a6')
      }.padding(12)

      if (this.shouldShowActions(order)) {
        Column() {
          if (this.role === 'STUDENT' && order.state === 'PENDING') {
            Button('立即支付')
              .width('100%')
              .height(48)
              .backgroundColor('#e74c3c')
              .fontColor(Color.White)
              .margin({ top: 24 })
              .onClick(() => {
                this.pathStack.pushPathByName('SelectVouchersPage',order.id,false);
              })

            Button('取消订单')
              .width('100%')
              .height(48)
              .backgroundColor(Color.White)
              .fontColor('#e74c3c')
              .border({ width: 1, color: '#e74c3c' })
              .margin({ top: 12 })
              .onClick(() => this.cancelOrder(order.id))
          } else if (this.role === 'STUDENT' && order.state === 'PAID') {
            // 学生 paid：取消（退款）
            Button('申请取消（退款）')
              .width('100%')
              .height(48)
              .backgroundColor('#e74c3c')
              .fontColor(Color.White)
              .margin({ top: 24 })
              .onClick(() => this.cancelOrder(order.id))
          } else if (this.role === 'TEACHER' && (order.state === 'PENDING' || order.state === 'PAID')) {
            // 老师 pending/paid：取消
            Button('取消订单')
              .width('100%')
              .height(48)
              .backgroundColor('#e74c3c')
              .fontColor(Color.White)
              .margin({ top: 24 })
              .onClick(() => this.cancelOrder(order.id))
          }
        }
        .width('100%')
        .padding({ bottom: 24 })
      }
    }
    .width('100%')
    .backgroundColor('#f8f9fa')
    .borderRadius(12)
    .margin({ top: 16 })
  }
      private shouldShowActions(order: Order): boolean {
        if (order.state === 'CANCELLED') return false;
        if (this.role === 'STUDENT') {
          return order.state === 'PENDING' || order.state === 'PAID';
        }
        if (this.role === 'TEACHER') {
          return order.state === 'PENDING' || order.state === 'PAID';
        }
        return false;
      }

      private async cancelOrder(orderId: number) {
        const success = await OrderService.cancelOrder(orderId);
        if (success) {
          this.promptAction.showToast({ message: '订单已取消' });
          setTimeout(() => {
            this.pathStack.pop();
          }, 1000);
        } else {
          this.promptAction.showToast({ message: '取消失败，请重试', duration: 2000 });
        }
      }
  private formatDateTime(isoString: string): string {
    const date = new Date(isoString);
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    const hour = String(date.getHours()).padStart(2, '0');
    const minute = String(date.getMinutes()).padStart(2, '0');
    return `${year}-${month}-${day} ${hour}:${minute}`;
  }
}