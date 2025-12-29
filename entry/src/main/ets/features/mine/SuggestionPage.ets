import { Suggestion, SuggestionService, CreateSuggestionRequest } from 'ets/utils/SuggestionService';
import { PromptAction } from '@kit.ArkUI';
import { SuggestionDetailPageParams } from './SuggestionDetailPage';

@Builder
export function SuggestionPageBuilder() {
  SuggestionPage();
}

@Component
struct SuggestionPage {
  private pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();
  
  @State suggestions: Suggestion[] = [];
  @State isLoading: boolean = false;
  @State error: string | null = null;
  @State isRefreshing: boolean = false;
  @State showCreateForm: boolean = false;
  @State newTitle: string = '';
  @State newContent: string = '';

  aboutToAppear() {
    this.loadSuggestions();
  }

  private async loadSuggestions() {
    this.isLoading = true;
    this.error = null;

    const data = await SuggestionService.getAllSuggestions();
    if (data !== null) {
      this.suggestions = data;
    } else {
      this.error = '加载建议反馈失败';
      this.suggestions = [];
    }
    this.isLoading = false;
  }

  private async createSuggestion() {
    if (!this.newTitle.trim()) {
      this.promptAction.showToast({ message: '请输入标题', duration: 2000 });
      return;
    }
    
    if (!this.newContent.trim()) {
      this.promptAction.showToast({ message: '请输入内容', duration: 2000 });
      return;
    }

    const request: CreateSuggestionRequest = {
      title: this.newTitle,
      content: this.newContent
    };

    const result = await SuggestionService.createSuggestion(request);
    if (result) {
      this.promptAction.showToast({ message: '建议提交成功', duration: 2000 });
      // 清空输入框
      this.newTitle = '';
      this.newContent = '';
      // 重新加载列表
      setTimeout(() => {
        this.loadSuggestions();
        this.showCreateForm = false;
      }, 1000);
    } else {
      this.promptAction.showToast({ message: '提交失败，请重试', duration: 2000 });
    }
  }

  // 格式化日期时间
  private formatDate(isoString: string): string {
    const date = new Date(isoString);
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    const hour = String(date.getHours()).padStart(2, '0');
    const minute = String(date.getMinutes()).padStart(2, '0');
    return `${year}-${month}-${day} ${hour}:${minute}`;
  }

  build() {
    NavDestination() {
      if (this.showCreateForm) {
        // 创建建议表单
        Column() {
          // 标题输入
          Column() {
            Text('标题')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })

            TextInput({
              placeholder: '请输入建议标题',
              text: $$this.newTitle,
            })
            .height(40)
            .fontSize(16)
            .border({
              width: 1,
              color: '#3498db'
            })
            .borderRadius(8)
            .padding({ left: 12, right: 12 })
            .backgroundColor('#f8f9fa')
            .fontColor('#3498db')
          }
          .padding({ left: 16, right: 16, top: 12, bottom: 12 })
          .width('100%')
          .backgroundColor('#f8f9fa')
          .margin({ bottom: 12 })

          // 内容输入
          Column() {
            Text('内容')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .alignSelf(ItemAlign.Start)
              .margin({ bottom: 8 })

            TextInput({
              placeholder: '请输入建议内容',
              text: $$this.newContent,
            })
            .height(120)
            .fontSize(16)
            .maxLines(5)
            .border({ width: 1, color: '#3498db' })
            .borderRadius(8)
            .padding({ left: 12, right: 12 })
            .backgroundColor('#f8f9fa')
            .fontColor('#3498db')
          }
          .padding({ left: 16, right: 16, top: 12, bottom: 12 })
          .width('100%')
          .backgroundColor('#f8f9fa')
          .margin({ bottom: 20 })

          // 按钮区域
          Row() {
            Button('取消')
              .width('45%')
              .height(48)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#2c3e50')
              .backgroundColor('#e0e0e0')
              .borderRadius(24)
              .onClick(() => {
                this.showCreateForm = false;
                this.newTitle = '';
                this.newContent = '';
              })

            Button('提交')
              .width('45%')
              .height(48)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
              .backgroundColor('#3498db')
              .borderRadius(24)
              .onClick(() => {
                this.createSuggestion();
              })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .padding({ left: 16, right: 16 })
        }
        .width('100%')
        .height('100%')
        .padding({ top: 10 })
        .backgroundColor('#F5F5F5')
      } else {
        // 建议列表
        Column() {
          if (this.isLoading && !this.isRefreshing) {
            Column() {
              LoadingProgress().width(30).height(30).margin({ top: 100 })
            }
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
          } else if (this.error && !this.isRefreshing) {
            Column() {
              Text(this.error).fontSize(16).fontColor('#e74c3c').margin({ top: 20 })
              Button('重试').onClick(() => this.loadSuggestions()).margin({ top: 16 })
            }
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
          } else {
            Refresh({
              refreshing: this.isRefreshing,
            }) {
              Column() {
                // 添加建议按钮
                Button('+ 添加建议')
                  .width('90%')
                  .height(48)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#FFFFFF')
                  .backgroundColor('#3498db')
                  .borderRadius(24)
                  .margin({ bottom: 16, top: 16 })
                  .onClick(() => {
                    this.showCreateForm = true;
                  })

                // 建议列表
                if (this.suggestions.length > 0) {
                  List({ space: 12 }) {
                    ForEach(this.suggestions, (suggestion: Suggestion) => {
                      ListItem() {
                        this.buildSuggestionItem(suggestion);
                      }
                    }, (suggestion: Suggestion) => `${suggestion.id}`)
                  }
                  .layoutWeight(1)
                } else {
                  Column() {
                    Text('暂无建议反馈').fontSize(16).fontColor('#95a5a6').margin({ top: 100 })
                  }
                  .layoutWeight(1)
                  .justifyContent(FlexAlign.Center)
                }
              }
              .layoutWeight(1)
            }
            .onRefreshing(() => {
              this.isRefreshing = true;
              this.loadSuggestions();
            })
            .onStateChange((status: RefreshStatus) => {
              if (status === RefreshStatus.Inactive) {
                this.isRefreshing = false;
              }
            })
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .backgroundColor('#f8f9fa')
      }
    }
    .title('建议反馈')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }

  @Builder
  buildSuggestionItem(suggestion: Suggestion) {
    Column() {
      Row() {
        Text(suggestion.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#2c3e50')
          .layoutWeight(1)
        
        Text(this.formatDate(suggestion.createTime))
          .fontSize(12)
          .fontColor('#95a5a6')
      }
      .width('100%')

      Text(suggestion.content)
        .fontSize(14)
        .fontColor('#7f8c8d')
        .margin({ top: 8 })
        .maxLines(3)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      Divider()
        .margin({ top: 12 })
        .strokeWidth(0.5)
        .color('#e0e0e0')
    }
    .padding(16)
    .backgroundColor('#f8f9fa')
    .borderRadius(12)
    .onClick(() => {
      // 跳转到建议详情页
      this.pathStack.pushPathByName('SuggestionDetailPage', { 
        suggestion: suggestion
      } as SuggestionDetailPageParams, false);
    })
  }
}