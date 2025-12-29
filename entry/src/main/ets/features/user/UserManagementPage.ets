import { UserResult, UserService } from 'ets/utils/UserService';
import { BASE_URL } from '../../utils/api';
import { PromptAction } from '@kit.ArkUI';

@Component
export struct UserManagementPage {
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();
  @State users: UserResult[] = [];
  @State isLoading: boolean = false;
  @State error: string | null = null;

  aboutToAppear(): void {
    this.loadUsers();
  }

  private async loadUsers() {
    this.isLoading = true;
    this.error = null;
    const data = await UserService.getAllUser();
    if (data) {
      this.users = data;
    } else {
      this.error = '加载用户列表失败';
    }
    this.isLoading = false;
  }

  build() {
    Column() {
      if (this.isLoading) {
        Row() {
          LoadingProgress()
            .width(40)
            .height(40)
        }
        .justifyContent(FlexAlign.Center)
        .layoutWeight(1)
      } else if (this.error) {
        // 错误状态
        Column() {
          Text(this.error)
            .fontSize(16)
            .fontColor('#e74c3c')
            .margin({ top: 50 })
          
          Button('重试')
            .margin({ top: 20 })
            .backgroundColor('#3498db')
            .fontColor(Color.White)
            .borderRadius(20)
            .onClick(() => {
              this.loadUsers();
            })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        // 用户列表
        List() {
          ForEach(this.users, (user: UserResult) => {
            ListItem() {
              Row() {
                // 用户头像
                Image(user.icon
                  ? BASE_URL + '/file' + user.icon
                  : $r('app.media.ic_mine')
                )
                  .width(60)
                  .height(60)
                  .borderRadius(30)
                  .objectFit(ImageFit.Cover)
                  .margin({ right: 15 })

                // 用户信息
                Column() {
                  Text(user.username)
                    .fontSize(18)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#2c3e50')
                  Text(`昵称: ${user.nickname}`)
                    .fontSize(14)
                    .fontColor('#7f8c8d')
                    .margin({ top: 5 })
                  Text(`角色: ${user.role}`)
                    .fontSize(14)
                    .fontColor('#27ae60')
                    .margin({ top: 5 })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Start)

              }
              .height(90)
              .padding({ left: 20, right: 20, top: 15, bottom: 15 })
              .backgroundColor(Color.White)
              .borderRadius(12)
              .margin({ left: 15, right: 15, bottom: 10 })
              .shadow({
                radius: 4,
                color: '#0000001a',
                offsetX: 0,
                offsetY: 2
              })
            }
          })
        }
        .layoutWeight(1)
        .padding({ top: 10 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
    .padding({ left: 10, right: 10 })
  }
}