import { Reservation, ReservationService, ReservationState } from 'ets/utils/ReservationService';
import { getRole } from 'ets/utils/StorageUtil';
import { getAppContext } from 'ets/entryability/EntryAbility';
import { PromptAction } from '@kit.ArkUI';
import { Order, OrderService, OrderState } from 'ets/utils/OrderService';

@Builder
export function ReservationDetailPageBuilder() {
  ReservationDetailPage();
}


const STATE_LABELS: Record<ReservationState, string> = {
  'pending': '待确认',
  'confirmed': '已确认',
  'completed': '已完成',
  'cancelled': '已取消'
};

// 预约状态颜色
const STATE_COLORS: Record<ReservationState, ResourceColor> = {
  'pending': '#FFA500',     // 橙色
  'confirmed': '#4CAF50',   // 绿色
  'completed': '#2196F3',   // 蓝色
  'cancelled': '#9E9E9E'    // 灰色
};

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
struct ReservationDetailPage {
  private pathStack: NavPathStack = new NavPathStack();
  private context = getAppContext();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();
  @State reservation: Reservation | null = null;
  @State isLoading: boolean = false;
  @State error: string | null = null;
  @State role:string='';
  @State orders: Order[] = [];

  aboutToAppear(): void {
    (async () => {
      this.role = await getRole(this.context);
    })();
  }

  private async loadReservation(id: number) {
    this.isLoading = true;
    this.error = null;

    const data = await ReservationService.getReservationById(id);
    if (data !== null) {
      this.reservation = data;
      // 加载订单数据
      await this.loadOrdersForReservation();
    } else {
      this.error = '加载预约详情失败';
    }

    this.isLoading = false;
  }

  private async handleCancel() {
    if (!this.reservation) return;

    const success = await ReservationService.cancelReservation(this.reservation.id);
    if (success) {
      this.promptAction.showToast({ message: '已取消预约' });
      this.loadReservation(this.reservation.id); // 刷新状态
    } else {
      this.promptAction.showToast({ message: '取消失败，请重试', duration: 2000 });
    }
  }
  private async handleConfirm() {
    if (!this.reservation) return;

    const success = await ReservationService.confirmReservation(this.reservation.id);
    if (success) {
      this.promptAction.showToast({ message: '已确认预约' });
      this.loadReservation(this.reservation.id);
    } else {
      this.promptAction.showToast({ message: '确认失败，请重试', duration: 2000 });
    }
  }

  private async handleComplete() {
    if (!this.reservation) return;

    const success = await ReservationService.completeReservation(this.reservation.id);
    if (success) {
      this.promptAction.showToast({ message: '预约已完成' });
      this.loadReservation(this.reservation.id);
    } else {
      this.promptAction.showToast({ message: '完成失败，请重试', duration: 2000 });
    }
  }
  private async handleCreateOrder() {
    this.pathStack.pushPathByName('CreateOrderPage', this.reservation, false);
  }
  // 获取当前预约的所有订单，并缓存
  private async loadOrdersForReservation() {
    if (this.reservation?.id) {
      const orders = await OrderService.getOrders(this.reservation.id);
      if (orders) {
        this.orders = orders;
      }
    }
  }

  private canConfirmReservation(): boolean {
    if (this.orders.length === 0) {
      // 如果老师还没创建任何订单，是否允许确认？
      // 根据你的业务：通常至少要有一个订单？还是允许"无订单直接确认"？
      // 假设：允许无订单直接确认（比如纯咨询服务）
      return true;
    }
    return this.orders.every(order => order.state === 'PAID');
  }
  
  // 格式化日期时间（复用逻辑）
  private formatDateTime(isoString: string): string {
    const date = new Date(isoString);
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    const hour = String(date.getHours()).padStart(2, '0');
    const minute = String(date.getMinutes()).padStart(2, '0');
    return `${year}-${month}-${day} ${hour}:${minute}`;
  }

  build() {
    NavDestination() {
      Column() {
        if (this.isLoading) {
          Column() {
            LoadingProgress()
              .width(30)
              .height(30)
              .margin({ top: 100 })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.error) {
          Column() {
            Text(this.error)
              .fontSize(16)
              .fontColor('#e74c3c')
              .margin({ top: 100 })
            Button('返回')
              .margin({ top: 20 })
              .onClick(() => {
                this.pathStack.pop();
              })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.reservation) {
          Column() {
            // 预约状态横幅（顶部醒目提示）
            Row() {
              Text(STATE_LABELS[this.reservation.state])
                .fontSize(18)
                .fontWeight(600)
                .fontColor(STATE_COLORS[this.reservation.state])
            }
            .width('100%')
            .padding({ top: 16, bottom: 16 })
            .backgroundColor('#f8f9fa')
            .justifyContent(FlexAlign.Center)

            Divider()
              .strokeWidth(0.5)
              .color('#e0e0e0')
              .margin({ top: 8 })

            // 主体信息卡片
            Column() {
              // 教师信息
              Row() {
                Text('教师')
                  .width(80)
                  .fontColor('#7f8c8d')
                Text(this.reservation.teacherName)
                  .layoutWeight(1)
                  .fontColor('#2c3e50')
              }
              .width('100%')
              .margin({ top: 12 })

              // 科目
              Row() {
                Text('科目')
                  .width(80)
                  .fontColor('#7f8c8d')
                Text(this.reservation.subjectName)
                  .layoutWeight(1)
                  .fontColor('#2c3e50')
              }
              .width('100%')
              .margin({ top: 12 })

              // 预约时间
              Row() {
                Text('时间')
                  .width(80)
                  .fontColor('#7f8c8d')
                Text(this.formatDateTime(this.reservation.startTime))
                  .layoutWeight(1)
                  .fontColor('#2c3e50')
              }
              .width('100%')
              .margin({ top: 12 })

              // 时长
              Row() {
                Text('时长')
                  .width(80)
                  .fontColor('#7f8c8d')
                Text(`${this.reservation.duration} 分钟`)
                  .layoutWeight(1)
                  .fontColor('#2c3e50')
              }
              .width('100%')
              .margin({ top: 12 })

              // 学生（可选：如果是教师视角）
              Row() {
                Text('学生')
                  .width(80)
                  .fontColor('#7f8c8d')
                Text(this.reservation.username)
                  .layoutWeight(1)
                  .fontColor('#2c3e50')
              }
              .width('100%')
              .margin({ top: 12 })

              Column() {
                // === 取消预约（仅 PENDING 状态）===
                if (this.reservation.state === 'PENDING') {
                  Button('取消预约')
                    .width('100%')
                    .height(44)
                    .margin({ top: 16 })
                    .backgroundColor('#ff4d4f')
                    .fontColor('#ffffff')
                    .onClick(() => this.handleCancel())
                }

                // === 老师专属操作 ===
                if (this.role === 'TEACHER') {
                  // 创建订单按钮（只要 pending 就能创建）
                  if (this.reservation.state === 'PENDING') {
                    Button('创建订单')
                      .width('100%')
                      .height(44)
                      .margin({ top: 12 })
                      .backgroundColor('#1890ff')
                      .fontColor('#ffffff')
                      .onClick(() => this.handleCreateOrder())
                  }

                  // 确认预约按钮（pending + 所有订单已支付）
                  if (this.reservation.state === 'PENDING' && this.canConfirmReservation()) {
                    Button('确认预约')
                      .width('100%')
                      .height(44)
                      .margin({ top: 12 })
                      .backgroundColor('#52c41a')
                      .fontColor('#ffffff')
                      .onClick(() => this.handleConfirm())
                  }

                  // 完成课程（仅 confirmed 状态）
                  if (this.reservation.state === 'CONFIRMED') {
                    Button('完成课程')
                      .width('100%')
                      .height(44)
                      .margin({ top: 12 })
                      .backgroundColor('#722ed1')
                      .fontColor('#ffffff')
                      .onClick(() => this.handleComplete())
                  }
                }
              }
              .padding({ top: 4 })

              // 订单列表
              if (this.orders.length > 0) {
                Column() {
                  Text('相关订单')
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .margin({ top: 20, bottom: 10 })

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
                            .margin({ top: 8 })
                            .onClick(() => {
                              this.pathStack.pushPathByName('OrderDetailPage', order, false);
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
                .width('100%')
                .margin({ top: 16 })
              } else {
                // 显示无订单提示
                Row() {
                  Text('暂无相关订单')
                    .fontSize(16)
                    .fontColor('#95a5a6')
                    .margin({ top: 20 })
                }
                .layoutWeight(1)
                .justifyContent(FlexAlign.Center)
              }
            }
            .padding(20)
            .backgroundColor('#f8f9fa')
            .borderRadius(12)
            .constraintSize({ minHeight: 300 })
            .margin({ top: 16 })
          }
          .width('100%')
          .backgroundColor('#f8f9fa')
        }

      }
    }
    .title('预约详情')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
      const params:Reservation= context.pathInfo.param as Reservation;
      if (params) {
        this.reservation = params;
        this.loadOrdersForReservation();
      }

    })

  }


}