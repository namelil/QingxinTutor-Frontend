
import type { NotificationItem } from './NotificationPage';

@Builder
export function NotificationDetailPageBuilder() {
  NotificationDetailPage();
}

@Component
struct NotificationDetailPage {
  private pathStack: NavPathStack = new NavPathStack();
  @State notification: NotificationItem | null = null;

  build() {
    NavDestination() {
      Column() {

        // 内容区域
        Scroll() {
          Column() {
            Text(this.notification!.title)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .width('100%')
              .padding({ top: 20, left: 16, right: 16 })

            Text(this.notification!.createTime)
              .fontSize(12)
              .fontColor('#999999')
              .padding({ top: 8, left: 16, right: 16 })

            Divider()
              .width('100%')
              .margin({ top: 16, bottom: 16 })

            Text(this.notification!.content)
              .fontSize(16)
              .fontColor('#333333')
              .width('100%')
              .padding({ left: 16, right: 16 })
              .textIndent(28) // 首行缩进
          }
          .width('100%')
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#FFFFFF')
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
      const params:NotificationItem= context.pathInfo.param as NotificationItem;
      if (params) {
        this.notification = params;
      }
    })

  }
}