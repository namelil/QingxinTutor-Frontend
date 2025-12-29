import { ApiResult, postRequest } from 'ets/utils/api'
import { UserAuthResult } from 'ets/pages/LoginPage';
import { PromptAction } from '@kit.ArkUI';

@Builder
export function RegisterStudentPageBuilder() {
  RegisterStudentPage();
}

@Component
struct RegisterStudentPage {
  private pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();
  @State email: string = ''
  @State username: string = ''
  @State password: string = ''
  @State confirmPassword: string = '';
  @State code: string = ''
  @State isCounting: boolean = false; // 是否处于倒计时期间
  @State countdown: number = 60;
  private isConfirmMatch(): boolean {
    return this.password === this.confirmPassword && this.password !== '';
  }
  build() {
    NavDestination() {
      Column({ space: 16 }) {
        TextInput({ placeholder: '请输入邮箱' })
          .width('100%')
          .margin({ top: 20 })
          .onChange(val => this.email = val)

        TextInput({ placeholder: '请输入用户名' })
          .width('100%')
          .margin({ top: 20 })
          .onChange(val => this.username = val)

        TextInput({ placeholder: '请输入密码' })
          .type(InputType.Password)
          .margin({ top: 20 })
          .width('100%')
          .onChange(val => this.password = val)

        Text('至少8位,包含大小写字母、数字和特殊字符')
          .fontColor(Color.Grey)

        TextInput({ placeholder: '请再次输入密码' })
          .type(InputType.Password)
          .width('100%')
          .onChange(val => this.confirmPassword = val)

        Row({ space: 10 }) {
          TextInput({ placeholder: '请输入验证码' })
            .layoutWeight(1)
            .onChange(val => this.code = val)

          Button(this.isCounting ? `${this.countdown}秒后重发` : '发送验证码')
            .width('30%')
            .height(40)
            .enabled(!this.isCounting && !!this.email.trim())
            .onClick(async () => {
              if (this.email) {
                const response = await postRequest<string>("/api/auth/send-code", JSON.stringify({
                  email: this.email,
                  purpose: "register",
                }));
                if (response && response.code == 1) {
                  this.promptAction.showToast({message : response.data , duration : 2000})
                  this.startCountdown();
                } else {
                  this.promptAction.showToast({message: response?.message, duration : 2000})
                }
              }
            })
        }
        .margin({ top: 20 })

        Button('注册')
          .type(ButtonType.Normal)
          .width('100%')
          .enabled(this.isConfirmMatch())
          .height(50)
          .margin({ top: 20 })
          .border({radius:25,color:'#007AFF'})
          .backgroundColor('#007AFF')
          .onClick(() => {
            if (this.email && this.username && this.password && this.code) {
              this.pathStack.pop();
              postRequest<UserAuthResult>("/api/auth/register-user", JSON.stringify({
                username: this.username,
                email: this.email,
                code: this.code,
                password: this.password
              }));
            }

          })
      }
      .padding(20)
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }

  private startCountdown() {
    if (this.isCounting) return; // 防止重复触发

    this.isCounting = true;
    this.countdown = 60;

    const timer = setInterval(() => {
      if (this.countdown > 0) {
        this.countdown--;
      } else {
        clearInterval(timer);
        this.isCounting = false;
      }
    }, 1000);
  }
}