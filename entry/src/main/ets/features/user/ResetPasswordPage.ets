import { ApiResult, postRequest } from 'ets/utils/api'
import { UserAuthResult } from 'ets/pages/LoginPage';
import { PromptAction } from '@kit.ArkUI';

interface PasswordRule {
  id: string;
  label: string;
}
@Builder
export function ResetPasswordPageBuilder() {
  ResetPasswordPage();
}

@Component
struct ResetPasswordPage {
  private pathStack: NavPathStack = new NavPathStack();
  @State email: string = ''
  @State code: string = ''
  @State newPassword: string = '';
  @State confirmPassword: string = '';
  @State isCounting: boolean = false; // 是否处于倒计时期间
  @State countdown: number = 60;
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();

  private readonly passwordRules: PasswordRule[] = [
    { id: 'length', label: '至少8位' },
    { id: 'lowercase', label: '包含小写字母' },
    { id: 'uppercase', label: '包含大写字母' },
    { id: 'digit', label: '包含数字' },
    { id: 'special', label: '包含特殊字符（如 !@#$%）' }
  ];
  private isRuleSatisfied(ruleId: string): boolean {
    const pwd = this.newPassword;
    switch (ruleId) {
      case 'length': return pwd.length >= 8;
      case 'lowercase': return /[a-z]/.test(pwd);
      case 'uppercase': return /[A-Z]/.test(pwd);
      case 'digit': return /\d/.test(pwd);
      case 'special': return /[!@#$%^&*()_+\-=\[\]{}|;:,.<>?]/.test(pwd);
      default: return false;
    }
  }
  private isPasswordValid(): boolean {
    return this.passwordRules.every(rule => this.isRuleSatisfied(rule.id));
  }

  // 判断两次密码是否一致
  private isConfirmMatch(): boolean {
    return this.newPassword === this.confirmPassword && this.newPassword !== '';
  }
  build() {
    NavDestination() {
      Column({ space: 16 }) {
        TextInput({ placeholder: '请输入邮箱' })
          .width('100%')
          .margin({ top: 20 })
          .onChange(val => this.email = val)
        Row({ space: 10 }) {
          TextInput({ placeholder: '请输入验证码' })
            .layoutWeight(1)
            .onChange(val => this.code = val)

          Button(this.isCounting ? `${this.countdown}秒后重发` :'发送验证码')
            .padding(10)
            .enabled(!this.isCounting && !!this.email.trim())
            .onClick(async () => {
              if (this.email) {
                const response = await postRequest<string>("/api/auth/send-code", JSON.stringify({
                  email: this.email,
                  purpose: "RESET_PASSWORD",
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


        TextInput({ placeholder: '请输入密码' })
          .type(InputType.Password)
          .margin({ top: 20 })
          .width('100%')
          .onChange(val => this.newPassword = val)


        TextInput({ placeholder: '请再次输入密码' })
          .type(InputType.Password)
          .width('100%')
          .onChange(val => this.confirmPassword = val)

        Column() {
          Text('密码需满足：')
            .fontSize(14)
            .fontColor('#AAAAAA')
            .margin({ bottom: 8 })

          ForEach(this.passwordRules, (rule: PasswordRule) => {
            Row() {
              Text(this.isRuleSatisfied(rule.id) ? '✅' : '❌')
                .fontSize(14)
                .fontColor(this.isRuleSatisfied(rule.id) ? '#4CAF50' : '#FF5252')
                .margin({ right: 8 })

              Text(rule.label)
                .fontSize(14)
                .fontColor(this.isRuleSatisfied(rule.id) ? '#CCCCCC' : '#777777')
            }
            .margin({ bottom: 4 })
          }, (rule: PasswordRule) => rule.id)
        }
        .width('100%')
        .margin({ bottom: 32 })

        // 确认按钮
        Button('确认')
          .width('100%')
          .height(52)
          .enabled(this.isPasswordValid() && this.isConfirmMatch())
          .backgroundColor(
            this.isPasswordValid() && this.isConfirmMatch()
              ? '#007DFF'
              : '#555555'
          )
          .fontColor(Color.White)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .borderRadius(12)
          .onClick(() => {
            if (this.email && this.code) {
              this.pathStack.pop();
              postRequest<UserAuthResult>("/api/auth/reset-password", JSON.stringify({
                email: this.email,
                code: this.code,
                newPassword: this.newPassword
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