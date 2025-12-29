import { postRequest, ApiResult, antiReplayPost } from "ets/utils/api";
import {
  saveToken,
  saveUsername, savePassword,
  setRememberMe, getToken,
  getUsername, getPassword,
  isRememberMeEnabled,
  saveRole,
  getRole
} from 'ets/utils/StorageUtil';
import { getAppContext } from 'ets/entryability/EntryAbility';
import { PromptAction } from "@kit.ArkUI";

@Builder
export function LoginPageBuilder() {
  LoginPage();
}

interface userInfo {
  id: string;
  username: string;
  role: string;
}

export interface UserAuthResult {
  token: string;
  tokenType: string;
  expireIn: number;
  user: userInfo;
}

@Component
struct LoginPage {
  pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();
  @State username: string = '';
  @State password: string = '';
  @State email: string = '';
  @State code: string = '';
  @State showError: string = '';
  @State rememberPassword: boolean = false; // 记住密码
  @State loginMode: 'code' | 'password' = 'code'; // 切换登录模式
  @State isCounting: boolean = false; // 是否处于倒计时期间
  @State countdown: number = 60;

  private validateCodeLogin(): boolean {
    return this.email.length > 0 && this.code.length > 0;
  }

  private validatePasswordLogin(): boolean {
    return this.username.length > 0 && this.password.length > 0;
  }

  aboutToAppear() {
    (async () => {
      try {
        const context = getAppContext();
        const token = await getToken(context);
        const role = await getRole(context);
        if (token !== ''&&role!='ADMIN') {
          this.pathStack.replacePathByName('MainPage',null,false)
        }
      } catch (error) {
        console.error('Auto-login check failed:', JSON.stringify(error));
      }
    })();
    this.loadSavedCredentials();
  }

  async loadSavedCredentials() {
    try {
      const context = getAppContext();
      const savedUsername = await getUsername(context);
      const savedPassword = await getPassword(context);
      const shouldRemember = await isRememberMeEnabled(context);

      this.username = savedUsername;
      this.rememberPassword = shouldRemember;

      if (shouldRemember && savedPassword) {
        this.password = savedPassword;
      }
    } catch (error) {
      console.error('Failed to load saved credentials:', JSON.stringify(error));
    }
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
  // 验证码登录
  handleCodeLogin() {
    if (!this.validateCodeLogin()) {
      this.showError = '请输入邮箱和验证码';
      return;
    }

    antiReplayPost<UserAuthResult>("/api/auth/login/email", JSON.stringify({
      email: this.email,
      code: this.code,
    })).then((result: ApiResult<UserAuthResult> | null) => {
      if (result && result.code == 1) {
        const context = getAppContext();
        saveToken(context, result.data.token);
        saveRole(context, result.data.user.role)
        this.pathStack.replacePathByName('MainPage', null, false);
      }
      else {
        this.showError = result?.message|| '登录失败';
      }
    });
  }

  // 密码登录
  handlePasswordLogin() {
    if (!this.validatePasswordLogin()) {
      this.showError = '请输入账号和密码';
      return;
    }
    const input = this.username.trim();
    let json:string;
    if (input.includes('@')) {
      json=JSON.stringify({
        email: this.username,
        password: this.password,
        timestamp: Date.now()
      })
    } else {
      json=JSON.stringify({
        username: this.username,
        password: this.password,
        timestamp: Date.now()
      })
    }
    antiReplayPost<UserAuthResult>("/api/auth/login/password", json)
      .then((result: ApiResult<UserAuthResult> | null) => {
      if (result && result.code == 1) {
        const context = getAppContext();
        if(result.data.user.role=='ADMIN'){
          saveToken(context, result.data.token);
          saveRole(context, result.data.user.role)
          this.pathStack.replacePathByName('AdminPage', null, false);
        }
        else{
          saveToken(context, result.data.token);
          saveRole(context, result.data.user.role)

          if (this.rememberPassword) {
            saveUsername(context, this.username);
            savePassword(context, this.password);
            setRememberMe(context, true);
          } else {
            savePassword(context, '');
            setRememberMe(context, false);
          }

          this.pathStack.replacePathByName('MainPage', null, false);
        }

      }
      else {
        this.showError = result?.message || '登录失败';
      }
    });
  }

  build() {
    NavDestination() {
      Column({ space: 20 }) {
        // 应用标题
        Text('倾心家教')
          .fontSize(36)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2c3e50')
          .margin({ top: 40, bottom: 10 })
        Text('专业家教服务，助力学习成长')
          .fontSize(16)
          .fontColor('#7f8c8d')
          .margin({ bottom: 40 })

        // 登录方式切换
        Row() {
          // 验证码登录按钮
          Column() {
            Text('验证码登录')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.loginMode === 'code' ? '#3498db' : '#95a5a6')
              .padding({ top: 10, bottom: 10, left: 20, right: 20 })
              .borderRadius(20)
              .onClick(() => this.loginMode = 'code')
            if(this.loginMode === 'code') {
              // 活跃状态指示器
              Row() {
                Circle()
                  .width(8)
                  .height(8)
                  .fill('#3498db')
                  .margin({ top: 8 })
              }
            }
          }.justifyContent(FlexAlign.Center)

          Blank().width(30)

          // 密码登录按钮
          Column() {
            Text('密码登录')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.loginMode === 'password' ? '#3498db' : '#95a5a6')
              .padding({ top: 10, bottom: 10, left: 20, right: 20 })
              .borderRadius(20)
              .onClick(() => this.loginMode = 'password')
            if(this.loginMode === 'password') {
              // 活跃状态指示器
              Row() {
                Circle()
                  .width(8)
                  .height(8)
                  .fill('#3498db')
                  .margin({ top: 8 })
              }
            }
          }.justifyContent(FlexAlign.Center)
        }.justifyContent(FlexAlign.Center)
        .width('100%')
        .margin({ bottom: 30 })

        Column({ space: 20 }) {
          if(this.loginMode === 'code') {
            TextInput({
              text: $$this.email,
              placeholder: '请输入邮箱地址',
            })
              .type(InputType.Email)
              .width('100%')
              .height(50)
              .padding({ left: 15, right: 15 })
              .borderRadius(12)
              .backgroundColor('#f8f9fa')
              .onChange(val => this.email = val)
              .fontColor('#3498db')

            Row() {
              // 验证码输入框
              TextInput({
                text: $$this.code,
                placeholder: '请输入验证码',
              })
                .type(InputType.Number)
                .width('60%')
                .height(50)
                .padding({ left: 15, right: 15 })
                .borderRadius(12)
                .backgroundColor('#f8f9fa')
                .onChange(val => this.code = val)
                .fontColor('#3498db')

              // 发送验证码按钮
              Button(this.isCounting ? `${this.countdown}秒后重发` : '发送验证码')
                .width('35%')
                .height(50)
                .borderRadius(12)
                .backgroundColor(this.isCounting ? '#bdc3c7' : '#3498db')
                .fontColor(Color.White)
                .fontSize(14)
                .enabled(!this.isCounting && !!this.email.trim())
                .onClick(async () => {
                  if (this.email) {
                    const response = await postRequest<string>("/api/auth/send-code", JSON.stringify({
                      email: this.email,
                      purpose: "LOGIN",
                    }));
                    if (response && response.code == 1) {
                      this.startCountdown();
                      this.promptAction.showToast({message : response.data , duration : 2000})
                    } else {
                      this.promptAction.showToast({message: response?.message, duration : 2000})
                    }
                  }
                })
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            .margin({ top: 10 })

            Text('未注册的邮箱将自动注册为学生')
              .fontSize(12)
              .fontColor('#95a5a6')
              .margin({top:10,bottom:10})

            // 登录按钮
            Button('登录')
              .width('100%')
              .height(50)
              .borderRadius(25)
              .backgroundColor('#3498db')
              .fontColor(Color.White)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .onClick(() => {
                  this.handleCodeLogin();
              })
              .margin({ top: 20 })
          }

          // 用户名/邮箱 + 密码输入（密码模式）
          if(this.loginMode === 'password') {
            // 用户名/邮箱输入框
            TextInput({
              text: $$this.username,
              placeholder: '请输入用户名或邮箱',

            })
              .type(InputType.Normal)
              .width('100%')
              .height(50)
              .padding({ left: 15, right: 15 })
              .borderRadius(12)
              .backgroundColor('#f8f9fa')
              .onChange(val => this.username = val)
              .fontColor('#3498db')

            // 密码输入框
            TextInput({
              text: $$this.password,
              placeholder: '请输入密码',

            })
              .type(InputType.Password)
              .width('100%')
              .height(50)
              .padding({ left: 15, right: 15 })
              .borderRadius(12)
              .backgroundColor('#f8f9fa')
              .onChange(val => this.password = val)
              .fontColor('#3498db')

            Row() {
              Row() {
                Checkbox({ name: 'remember' })
                  .select(this.rememberPassword)
                  .onChange((val) => this.rememberPassword = val)
                  .selectedColor('#3498db')
                Text('记住密码')
                  .fontSize(14)
                  .fontColor('#7f8c8d')
                  .margin({ left: 8 })
              }
              Text('忘记密码？')
                .margin({ left: 150})
                .fontSize(14)
                .fontColor('#3498db')
                .onClick(() => {
                  this.pathStack.pushPathByName('ResetPasswordPage', null, false);
                })
            }
            .alignItems(VerticalAlign.Center)
            .margin({ top: 10 })

            // 登录按钮
            Button('登录')
              .width('100%')
              .height(50)
              .borderRadius(25)
              .backgroundColor('#3498db')
              .fontColor(Color.White)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .onClick(() => {
                this.handlePasswordLogin();
              })
              .margin({ top: 15 })

            // 注册链接
            Row() {
              Text('还没有账户？')
                .fontSize(14)
                .fontColor('#7f8c8d')
              Text('立即注册')
                .fontSize(14)
                .fontColor('#3498db')
                .margin({ left: 5 })
                .onClick(() => {
                  this.pathStack.pushPathByName('RegisterPage', null, false);
                })
            }
            .width('100%')
            .justifyContent(FlexAlign.Center)
            .margin({ top: 15 })
          }
        }.padding({ left: 25, right: 25 })

        // 添加一些空白空间
        Column() {
          // 保持布局平衡
        }
        .layoutWeight(1)

        // 错误提示
        if(this.showError !== '') {
          Row() {
            Text(this.showError)
              .fontSize(14)
              .fontColor('#e74c3c')
              .maxLines(2)
          }
          .padding({ left: 15, right: 15, top: 10, bottom: 10 })
          .backgroundColor('#fadbd8')
          .borderRadius(8)
          .margin({ top: 15 })
          .animation({ duration: 300 })
        }
      }
      .width('100%')
      .height('100%')
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
}