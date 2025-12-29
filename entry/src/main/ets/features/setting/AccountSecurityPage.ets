
@Builder
export function AccountSecurityPageBuilder() {
  AccountSecurityPage();
}

@Component
struct AccountSecurityPage {
  private pathStack: NavPathStack = new NavPathStack();

  build() {
    NavDestination() {
      Column() {
        // 修改密码项
        Row() {
          Text('修改密码')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#000000') // 文字颜色白色
            .layoutWeight(1)
            .padding({ left: 16 })

          Image($r('app.media.ic_arrow_right'))
            .width(16)
            .height(16)
            .margin({ right: 16 })
        }
        .height(56)
        .backgroundColor('#FFFFFF') // 卡片背景颜色调整为深灰色
        .borderRadius(12)
        .margin({top:16})
        .onClick(() => {
          this.pathStack.pushPathByName("ChangePasswordPage",null,false);
        })

      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Center)
      .padding({ left: 20, right: 20 })
      .backgroundColor('#f5f5f5') // 深色背景
    }
    .title('账号与安全')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }

}