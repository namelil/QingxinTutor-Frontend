import { Order, OrderState, OrderService } from 'ets/utils/OrderService';

@Builder
export function OrderPageBuilder() {
  OrderPage();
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
struct OrderPage {
  private pathStack: NavPathStack = new NavPathStack();
  @State orders: Order[] = [];
  @State isLoading: boolean = false;
  @State error: string | null = null;
  @State isRefreshing: boolean = false;

  aboutToAppear() {
    this.loadOrders();
  }
  private async loadOrders(showLoading: boolean = true) {
    if (showLoading) {
      this.isLoading = true;
    }
    this.error = null;

    const data = await OrderService.getOrders();
    if (data !== null) {
      this.orders = data;
    } else {
      this.error = '加载订单失败';
      this.orders = [];
    }
    this.isLoading = false;
    this.isRefreshing = false;
  }

  build() {
    NavDestination() {
      Column() {
        if (this.isLoading && !this.isRefreshing) {
          Column() {
            LoadingProgress().width(30).height(30).margin({ top: 100 })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.error && !this.isRefreshing) {
          Column() {
            Text(this.error).fontSize(16).fontColor('#e74c3c').margin({ top: 20 })
            Button('重试').onClick(() => this.loadOrders(true)).margin({ top: 16 })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.orders.length === 0 && !this.isRefreshing) {
          Column() {
            Text('暂无订单').fontSize(16).fontColor('#95a5a6').margin({ top: 100 })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          Refresh({
            refreshing: this.isRefreshing,
          }) {
            List({ space: 12 }) {
              ForEach(this.orders, (order: Order) => {
                ListItem() {
                  Column() {
                    Row() {
                      Text(order.item)
                        .fontSize(16)
                        .fontWeight(500)
                        .fontColor('#2c3e50')
                        .layoutWeight(1)

                      Text(ORDER_STATE_LABELS[order.state])
                        .fontSize(12)
                        .fontColor(ORDER_STATE_COLORS[order.state])
                        .padding({left:8,top:4})
                        .backgroundColor('#f0f0f0')
                        .borderRadius(12)
                    }
                    .width('100%')

                    // 总价 = 单价 × 数量
                    Text(`¥${(order.price).toFixed(2)} × ${order.quantity}`)
                      .fontSize(14)
                      .fontColor('#e74c3c')
                      .margin({ top: 4 })

                    Text(`预约 #${order.reservationId}`)
                      .fontSize(12)
                      .fontColor('#7f8c8d')
                      .margin({ top: 2 })

                    Text(this.formatDateTime(order.createTime))
                      .fontSize(12)
                      .fontColor('#95a5a6')
                      .margin({ top: 2 })

                    Divider()
                      .margin({ top: 12 })
                      .strokeWidth(0.5)
                      .color('#e0e0e0')

                    Button('查看详情')
                      .width('100%')
                      .height(36)
                      .backgroundColor('#3498db')
                      .fontColor(Color.White)
                      .margin({ top: 8 })
                      .onClick(() => {
                        this.pathStack.pushPathByName('OrderDetailPage',order, false);
                      })
                  }
                  .padding(16)
                  .backgroundColor('#f8f9fa')
                  .borderRadius(12)
                  .constraintSize({ minHeight: 100 })
                }
              }, (order: Order) => `${order.id}-${order.state}`)
            }
            .layoutWeight(1)
            .margin({ bottom: 16 })
          }
          .onRefreshing(() => {
            this.isRefreshing = true;
            this.loadOrders(true);
          })
          .onStateChange((status: RefreshStatus) => {
            if (status === RefreshStatus.Inactive) {
              this.isRefreshing = false;
            }
          })
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16 })
      .backgroundColor('#f8f9fa')
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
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