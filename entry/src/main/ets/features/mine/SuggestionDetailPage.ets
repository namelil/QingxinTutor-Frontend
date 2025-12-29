import { Suggestion } from 'ets/utils/SuggestionService';

export interface SuggestionDetailPageParams {
  suggestion: Suggestion;
}

@Builder
export function SuggestionDetailPageBuilder() {
  SuggestionDetailPage();
}

@Component
struct SuggestionDetailPage {
  private pathStack: NavPathStack = new NavPathStack();
  
  @State suggestion: Suggestion | null = null;

  build() {
    NavDestination() {
      if (this.suggestion) {
        Column() {
          // 标题区域
          Column() {
            Text(this.suggestion.title)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .alignSelf(ItemAlign.Start)
              .maxLines(3)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16, bottom: 8 })
          .backgroundColor('#f8f9fa')

          // 内容区域
          Column() {
            Text(this.suggestion.content)
              .fontSize(16)
              .alignSelf(ItemAlign.Start)
              .maxLines(20)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16, bottom: 16 })
          .backgroundColor('#f8f9fa')
          .margin({ bottom: 12 })

          // 创建时间区域
          Column() {
            Text(`提交时间: ${this.formatDate(this.suggestion.createTime)}`)
              .fontSize(14)
              .fontColor('#95a5a6')
              .alignSelf(ItemAlign.Start)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 8, bottom: 16 })
          .backgroundColor('#f8f9fa')
        }
        .width('100%')
        .height('100%')
        .padding({ top: 10 })
        .backgroundColor('#f8f9fa')
      } else {
        Column() {
          Text('建议详情')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 50 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      }
    }
    .title('建议详情')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
      const params = context.pathInfo.param as SuggestionDetailPageParams;
      if (params && params.suggestion) {
        this.suggestion = params.suggestion;
      }
    })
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
}