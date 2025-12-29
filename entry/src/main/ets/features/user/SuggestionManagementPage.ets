import { Suggestion, SuggestionService } from 'ets/utils/SuggestionService';
import { PromptAction } from '@kit.ArkUI';

@Component
export struct SuggestionManagementPage {
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();
  @State suggestions: Suggestion[] = [];
  @State isLoading: boolean = false;
  @State error: string | null = null;

  aboutToAppear(): void {
    this.loadSuggestions();
  }

  private async loadSuggestions() {
    this.isLoading = true;
    this.error = null;
    const data = await SuggestionService.getAllAdminSuggestions();
    if (data) {
      this.suggestions = data;
    } else {
      this.error = '暂无建议';
    }
    this.isLoading = false;
  }

  build() {
    Column() {
      if (this.isLoading) {
        // 加载状态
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
          
          Button('刷新')
            .margin({ top: 20 })
            .backgroundColor('#3498db')
            .fontColor(Color.White)
            .borderRadius(20)
            .onClick(() => {
              this.loadSuggestions();
            })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        // 建议列表
        if (this.suggestions.length === 0) {
          Column() {
            Image($r('app.media.mine_ic_suggestion'))
              .width(80)
              .height(80)
              .margin({ bottom: 20 })
            Text('暂无建议')
              .fontSize(16)
              .fontColor('#95a5a6')
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else {
          List() {
            ForEach(this.suggestions, (suggestion: Suggestion) => {
              ListItem() {
                Column() {
                  // 建议标题
                  Text(suggestion.title)
                    .fontSize(18)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#2c3e50')
                    .margin({ bottom: 10 })

                  // 建议内容
                  Text(suggestion.content)
                    .fontSize(14)
                    .fontColor('#34495e')
                    .maxLines(4)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .margin({ bottom: 10 })

                  // 建议时间
                  Text(suggestion.createTime)
                    .fontSize(12)
                    .fontColor('#95a5a6')

                  Divider()
                    .margin({ top: 15, bottom: 15 })
                    .color('#ecf0f1')
                }
                .padding({ left: 20, right: 20, top: 20, bottom: 20 })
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
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
    .padding({ left: 10, right: 10 })
  }
}