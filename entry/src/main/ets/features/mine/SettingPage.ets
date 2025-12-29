import { getAppContext } from "../../entryability/EntryAbility";
import { saveToken } from "../../utils/StorageUtil";

@Builder
export function SettingPageBuilder() {
  SettingPage();
}

@Component
struct SettingPage {
  private pathStack: NavPathStack = new NavPathStack();

  build() {
    NavDestination() {
      Column() {
        Row() {
          Text('账号与安全')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#2c3e50')
            .layoutWeight(1)
            .padding({ left: 16 })

          Image($r('app.media.ic_arrow_right'))
            .width(16)
            .height(16)
            .margin({ right: 16 })
        }
        .height(56)
        .backgroundColor('#f8f9fa')
        .border({
          radius:12,
          width: 1,
          color: '#E0E0E0',
          style: BorderStyle.Solid
        })
        .shadow({
          radius: 8,
          color: '#00000020',
          offsetX: 0,
          offsetY: 2
        })
        .padding({ top: 8, bottom: 8 })
        .margin({ top: 40, bottom: 32 })
        .onClick(() => {
          this.pathStack.pushPathByName("AccountSecurityPage",null,false);
        })

        Button('退出登录')
          .width(200)
          .height(48)
          .fontColor(Color.White)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .backgroundColor('#3498db')
          .borderRadius(24)
          .onClick(() => {
            const context = getAppContext();
            saveToken(context ,'');
            this.pathStack.clear()
            this.pathStack.pushPathByName("LoginPage", null, false);
          })
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Center)
      .padding({ left: 20, right: 20 })
      .backgroundColor('#f8f9fa')
    }
    .title('设置')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
}