import { PromptAction } from "@kit.ArkUI";
import { ApiResult, postRequest } from "ets/utils/api";
import { UserResult } from "ets/utils/UserService";
import { getAppContext } from 'ets/entryability/EntryAbility';
import { isRememberMeEnabled, savePassword } from "ets/utils/StorageUtil";

interface PasswordRule {
  id: string;      // 唯一标识，用于 ForEach key
  label: string;   // 显示文本
}

@Builder
export function ChangePasswordPageBuilder() {
  ChangePasswordPage();
}

@Component
struct ChangePasswordPage {
  private pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();

  @State newPassword: string = '';
  @State confirmPassword: string = '';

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

  // 判断新密码是否符合所有规则
  private isPasswordValid(): boolean {
    return this.passwordRules.every(rule => this.isRuleSatisfied(rule.id));
  }

  // 判断两次密码是否一致
  // TODO: delete
  private isConfirmMatch(): boolean {
    return this.newPassword === this.confirmPassword && this.newPassword !== '';
  }

  // 提交修改
  private onSubmit() {
    if (!this.isPasswordValid()) {
      this.promptAction.showToast({ message: '新密码不符合安全要求', duration: 2000 });
      return;
    }
    if (!this.isConfirmMatch()) {
      this.promptAction.showToast({ message: '两次密码不一致', duration: 2000 });
      return;
    }
    postRequest<UserResult>("/api/user/update-password", JSON.stringify({
      newPassword: this.newPassword
    })).then(async (result: ApiResult<UserResult> | null) => {
      if (result && result.code == 1) {
        const context = getAppContext();
        const shouldRemember = await isRememberMeEnabled(context);
        if(shouldRemember){
          savePassword(context, this.newPassword);
        }
        this.promptAction.showToast({ message: '密码修改成功', duration: 2000 });
        this.pathStack.pop(); // 返回上一页
      }else{
        this.promptAction.showToast({ message: result?.message||'密码修改失败', duration: 2000 });
      }});


  }

  build() {
    NavDestination() {
      Column() {

        // 新密码输入
        TextInput({
          placeholder: '请输入新密码',
          text: $$this.newPassword
        })
          .type(InputType.Password)
          .width('100%')
          .height(52)
          .margin({ top:24,bottom: 16 })
          .border({radius:10,width:1})
          .padding(14)
          .backgroundColor('#FFFFFF')
          .borderColor(this.isPasswordValid() ? '#4CAF50' : '#FF5252')

        // 确认密码输入
        TextInput({
          placeholder: '请再次输入新密码',
          text: $$this.confirmPassword
        })
          .type(InputType.Password)
          .width('100%')
          .height(52)
          .margin({ bottom: 24 })
          .border({radius:10,width:1})
          .padding(14)
          .backgroundColor('#FFFFFF')
          .borderColor(
            this.confirmPassword === ''
              ? '#666666'
              : this.isConfirmMatch() ? '#4CAF50' : '#FF5252'
          )

        // 密码规则说明（动态反馈）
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
            this.onSubmit();
          })
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 24, right: 24 })
      .backgroundColor('#f5f5f5')
    }
    .title('修改密码')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
}