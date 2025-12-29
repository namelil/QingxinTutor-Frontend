
@Builder
export function RegisterPageBuilder() {
  RegisterPage();
}

@Component
struct RegisterPage {
  private pathStack: NavPathStack = new NavPathStack();

  build() {
    NavDestination() {
      Column({ space: 20 }) {
        Text('请选择您的身份')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.Center)

        Button('学生')
          .width('100%')
          .height(60)
          .backgroundColor('#007AFF')
          .foregroundColor(Color.White)
          .fontSize(16)
          .onClick(() => {
            this.pathStack.pushPathByName('RegisterStudentPage',null,false);
          })

        // 老师按钮
        Button('老师')
          .width('100%')
          .height(60)
          .backgroundColor('#FF9500')
          .foregroundColor(Color.White)
          .fontSize(16)
          .onClick(() => {
            this.pathStack.pushPathByName('RegisterTeacherPage',null,false);
          })
      }
      .padding(30)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
}