import { PromptAction } from '@kit.ArkUI';
import { BASE_URL } from '../../utils/api';
import { UserResult, UserService } from '../../utils/UserService';
import { picker } from '@kit.CoreFileKit';

@Builder
export function ProfilePageBuilder() {
  ProfilePage();
}

@Component
struct ProfilePage {
  private pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();
  @State userResult: UserResult | null = null;

  @State username: string = '';
  @State nickname: string | null = null;
  @State address: string | null = null;   // 地址
  @State iconUrl: string| null = null; // 默认头像

  build() {
    NavDestination() {
      Column() {
        // 标题
        Text('个人资料')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2c3e50')
          .padding({ top: 20, bottom: 20 })

        // 头像区域
        Column() {
          Image(this.iconUrl ? this.iconUrl
            : $r('app.media.ic_mine'))
            .width(80)
            .height(80)
            .borderRadius(40)
            .onClick(async () => {
              this.promptAction.showToast({
                message: '请在相册中选择新头像',
                duration: 2000
              });
              const documentSelectOptions = new picker.DocumentSelectOptions();
              documentSelectOptions.fileSuffixFilters = [
                'jpeg',
                'jpg',
                'png',
              ];
              documentSelectOptions.maxSelectNumber = 1;
              // 2. 创建选择器并打开
              const documentPicker = new picker.DocumentViewPicker();
              const result = await documentPicker.select(documentSelectOptions);
              // 3. 检查结果
              if (!result || result.length === 0) {
                return;
              }

              const fileUri: string = result[0];
              UserService.updateAvatar(fileUri).then((result) => {
                if (result && result.code == 1) {
                  this.iconUrl = BASE_URL +　'/file' + result.data.icon!;
                  this.promptAction.showToast({
                    message: '头像上传成功' + this.iconUrl,
                    duration: 2000
                  });
                } else {
                  this.promptAction.showToast({
                    message: '头像上传失败',
                    duration: 2000
                  });
                }
              });
            })
            .margin({ bottom: 16 })

          Text('点击更换头像')
            .fontSize(14)
            .fontColor('#7f8c8d')
        }
        .margin({ bottom: 24 })

        // 用户名
        Stack() {
          TextInput({
            text: $$this.username,
            placeholder: '请输入用户名'
          })
            .width('100%')
            .height(48)
            .border({radius:8,width:1,color:'#3498db'})
            .padding({ top: 12, left: 12, right: 12, bottom: 12 })
            .backgroundColor('#f8f9fa')
            .fontColor('#3498db')

          Text('用户名')
            .fontSize(12)
            .fontColor('#2c3e50')
            .backgroundColor('#f8f9fa')
            .padding({ left: 4, right: 4 })
            .position({ x: 8, y: -10 })
        }
        .width('70%')
        .margin({ bottom: 24 })

        // 昵称
        Stack() {
          TextInput({
            text: $$this.nickname,
            placeholder: '请输入昵称'
          })
            .width('100%')
            .height(48)
            .border({radius:8,width:1,color:'#3498db'})
            .padding({ top: 12, left: 12, right: 12, bottom: 12 })
            .backgroundColor('#f8f9fa')
            .fontColor('#3498db')

          Text('昵称')
            .fontSize(12)
            .fontColor('#2c3e50')
            .backgroundColor('#f8f9fa')
            .padding({ left: 4, right: 4 })
            .position({ x: 8, y: -10 })
        }
        .width('70%')
        .margin({ bottom: 24 })

        // 地址
        Column() {
          TextInput({
            text: $$this.address,
            placeholder: '请输入地址'
          })
            .width('70%')
            .height(48)
            .margin({ bottom: 16 })
            .border({radius:8,width:1,color:'#3498db'})
            .padding(12)
            .backgroundColor('#f8f9fa')
            .fontColor('#3498db')
          Text('地址')
            .fontSize(12)
            .fontColor('#2c3e50')
            .backgroundColor('#f8f9fa')
            .padding({ left: 4, right: 4 })
            .position({ x: 8, y: -10 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ bottom: 32 })

        Button('保存')
          .width('90%')
          .height(48)
          .backgroundColor('#3498db')
          .fontColor(Color.White)
          .fontSize(16)
          .borderRadius(24)
          .onClick(() => {
            UserService.updateInfo(this.username, this.nickname, this.address).then((result) => {
              if (result?.code == 1) {
                globalThis.refreshMine();
                globalThis.refreshMine = null;
                this.pathStack.pop(false);
                this.promptAction.showToast({
                  message: '资料已保存',
                  duration: 2000
                });
              } else {
                this.promptAction.showToast({
                  message: result?.message,
                  duration: 2000
                });
              }
            });
          })
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Center)
      .padding({ left: 20, right: 20 })
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
      const params: UserResult = context.pathInfo.param as UserResult;
      if (params) {
        this.userResult = params;
        this.username= this.userResult.username;
        this.nickname= this.userResult.nickname;
        this.address = this.userResult.address;   // 地址
        this.iconUrl = this.userResult.icon ? BASE_URL +　'/file' + this.userResult.icon: null;
      }
    })
  }
}