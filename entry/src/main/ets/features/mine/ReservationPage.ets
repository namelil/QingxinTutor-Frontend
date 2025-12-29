// ReservationPage.ets

import { Reservation, ReservationState, ReservationService } from 'ets/utils/ReservationService'; // 👈 路径按实际调整

// 预约状态标签映射（用于显示中文）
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
@Component
struct ReservationListByState {
  private state: ReservationState='pending';
  private pathStack: NavPathStack|null=null;

  @State reservations: Reservation[] = [];
  @State isLoading: boolean = false;
  @State error: string | null = null;
  aboutToAppear() {
    this.loadReservations();
  }

  private async loadReservations() {
    this.isLoading = true;
    this.error = null;
    const data = await ReservationService.getReservations(this.state);
    if (data !== null) {
      this.reservations = data;
    } else {
      this.error = '加载失败';
      this.reservations = [];
    }
    this.isLoading = false;
  }

  build() {
    if (this.isLoading) {
      Column() {
        LoadingProgress().width(30).height(30).margin({ top: 100 })
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
    } else if (this.error) {
      Column() {
        Text(this.error).fontSize(16).fontColor('#e74c3c').margin({ top: 20 })
        Button('重试').margin({ top: 16 }).onClick(() => this.loadReservations())
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
    } else if (this.reservations.length === 0) {
      Column() {
        Text('暂无预约').fontSize(16).fontColor('#95a5a6').margin({ top: 100 })
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
    } else {
      List({ space: 12 }) {
        ForEach(this.reservations, (item: Reservation) => {
          ListItem() {
            Column() {
              Row() {
                Text(`${item.teacherName} · ${item.subjectName}`)
                  .fontSize(16)
                  .fontWeight(500)
                  .fontColor('#2c3e50')
                  .layoutWeight(1)

                Text(STATE_LABELS[item.state])
                  .fontSize(12)
                  .fontColor(STATE_COLORS[item.state])
                  .padding({ left: 8, right: 8 })
                  .backgroundColor('#f0f0f0')
                  .borderRadius(12)
              }
              .width('100%')

              Text(this.formatDateTime(item.startTime))
                .fontSize(14)
                .fontColor('#7f8c8d')
                .margin({ top: 4 })

              Text(`时长：${item.duration} 分钟`)
                .fontSize(14)
                .fontColor('#7f8c8d')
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
                  // 使用 pathStack 跳转（你原代码的方式）
                  this.pathStack?.pushPathByName('ReservationDetailPage',item, false);
                })
            }
            .padding(16)
            .backgroundColor('#f8f9fa')
            .borderRadius(12)
            .constraintSize({ minHeight: 120 })
          }
        }, (item: Reservation) => `${item.id}`)
      }
      .layoutWeight(1)
      .margin({ bottom: 16 })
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
@Component
struct ReservationPage {
  private pathStack: NavPathStack = new NavPathStack();

  @State reservations: Reservation[] = [];
  @State isLoading: boolean = false;
  @State error: string | null = null;
  @State activeTab: ReservationState = 'pending'; // 默认 tab

  // 加载预约数据
  private async loadReservations(state: ReservationState = this.activeTab) {
    this.isLoading = true;
    this.error = null;

    const data = await ReservationService.getReservations(state);
    if (data !== null) {
      this.reservations = data;
    } else {
      this.error = '加载失败，请重试';
      this.reservations = [];
    }

    this.isLoading = false;
  }

  aboutToAppear() {
    this.loadReservations();
  }

  build() {
    NavDestination() {
      Column() {
        // Tab 切换（可选，若不需要可注释掉）
        Tabs() {
          TabContent() {
            ReservationListByState({ state: 'pending', pathStack: this.pathStack })
          }.tabBar('待确认')

          TabContent() {
            ReservationListByState({ state: 'confirmed', pathStack: this.pathStack })
          }.tabBar('已确认')

          TabContent() {
            ReservationListByState({ state: 'completed', pathStack: this.pathStack })
          }.tabBar('已完成')

          TabContent() {
            ReservationListByState({ state: 'cancelled', pathStack: this.pathStack })
          }.tabBar('已取消')
        }
        .barHeight(40)
        .onChange((index: number) => {
          const states: ReservationState[] = ['pending', 'confirmed', 'completed', 'cancelled'];
          this.activeTab = states[index];
          this.loadReservations(this.activeTab);
        })
        .margin({ bottom: 12 })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })
      .backgroundColor('#f8f9fa')

    }
    .title('我的预约')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }

  // 工具方法：格式化时间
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

@Builder
export function ReservationPageBuilder() {
  ReservationPage();
}