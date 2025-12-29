import { get } from "ets/utils/api";
import { PromptAction } from "@kit.ArkUI";

export interface NotificationItem {
  id: number;
  title: string;
  content: string;
  createTime: string;
}

@Builder
export function NotificationPageBuilder() {
  NotificationPage();
}

@Component
struct NotificationPage {
  private pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();

  @State notifications: NotificationItem[] = [];
  @State isLoading: boolean = true;

  aboutToAppear() {
    this.loadNotifications();
  }

  private async loadNotifications() {
    this.isLoading = true;
    const result = await get<NotificationItem[]>('/api/notification/all?type=global');
    let all:NotificationItem[] = [];
    if (result?.code === 1 && Array.isArray(result.data)) {
      all=all.concat(result.data)
    } else {
      this.promptAction.showToast({ message: '通知加载失败', duration: 2000 });
    }
    const res = await get<NotificationItem[]>('/api/notification/all?type=personal');
    if (res?.code === 1 && Array.isArray(res.data)) {
      all=all.concat(res.data)
    } else {
      this.promptAction.showToast({ message: '通知加载失败', duration: 2000 });
    }
    this.notifications=all;
    this.isLoading = false;
  }
  @Builder renderNotificationItem(item: NotificationItem) {
    Row() {
      Column() {
        Text(item.title)
          .fontSize(16)
          .fontWeight(FontWeight.Normal)
          .fontColor('#666666')
          .width('100%')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(item.content)
          .fontSize(14)
          .fontColor('#888888')
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 4 })
      }
      .layoutWeight(1)

      Text(this.formatTime(item.createTime))
        .fontSize(12)
        .fontColor('#999999')
        .padding({ left: 12 })
    }
    .width('100%')
    .padding({ top: 12, bottom: 12, left: 16, right: 16 })
    .onClick(() => {
      this.pathStack.pushPathByName('NotificationDetailPage', item, false);
    })
  }

  private formatTime(isoString: string): string {
    try {
      const date = new Date(isoString);
      const now = new Date();
      const diffMs = now.getTime() - date.getTime();
      const diffHours = Math.floor(diffMs / (1000 * 60 * 60));

      if (diffHours < 1) return '刚刚';
      if (diffHours < 24) return `${diffHours}小时前`;
      if (date.getFullYear() === now.getFullYear()) {
        return `${date.getMonth() + 1}月${date.getDate()}日`;
      }
      return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;
    } catch (e) {
      return isoString.split('T')[0] || isoString;
    }
  }
  build() {
    NavDestination() {
      Column() {
        if (this.isLoading) {
          // 加载中
          Column() {
            LoadingProgress()
              .width(30)
              .height(30)
              .margin({ top: 50 })
          }
          .layoutWeight(1)
        } else if (this.notifications.length === 0) {
          // 无通知
          Column() {
            Text('暂无通知')
              .fontSize(16)
              .fontColor('#999999')
              .margin({ top: 100 })
          }
          .layoutWeight(1)
        } else {
          // 通知列表
          List({ space: 1 }) {
            ForEach(this.notifications, (item: NotificationItem) => {
              ListItem() {
                this.renderNotificationItem(item)
              }
              .backgroundColor('#FFFFFF')
            })
          }
          .layoutWeight(1)
          .width('100%')
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#f5f5f5')
    }
    .title('通知')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
}