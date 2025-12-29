import { Review, ReviewService } from 'ets/utils/ReviewService';
import { PromptAction } from '@kit.ArkUI';
import { GeneratedTypeLiteralInterface_1 } from 'ets/pages/TeacherPage';

@Component
struct ReviewDetailPage {
  private pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();
  
  @State review: Review | null = null;
  @State isLoading: boolean = false;


  // 显示评分星星
  private renderRatingStars(rating: number) {
    let stars: string = '';
    for (let i = 0; i < 5; i++) {
      if (i < rating) {
        stars += '★';
      } else {
        stars += '☆';
      }
    }
    return stars;
  }

  build() {
    NavDestination() {
      if (this.isLoading) {
        Column() {
          LoadingProgress().width(30).height(30).margin({ top: 100 })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (!this.review) {
        Column() {
          Text('评价信息无效')
            .fontSize(16)
            .fontColor('#e74c3c')
            .margin({ top: 100 })
        }
      } else {
        this.buildReviewDetail(this.review);
      }
    }
    .title('评价详情')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
      const params = context.pathInfo.param as Review;
      if (params) {
        this.review = params;
      }
    })
  }

  @Builder
  buildReviewDetail(review: Review) {
    Column() {
      // 教师姓名
      Row() {
        Text('教师姓名').width(100).fontColor('#7f8c8d')
        Text(review.teacherName).layoutWeight(1).fontColor('#2c3e50')
      }.padding(12)

      Divider().strokeWidth(0.5).color('#eee')

      // 评分
      Row() {
        Text('评分').width(100).fontColor('#7f8c8d')
        Row() {
          Text(this.renderRatingStars(review.rating))
            .fontColor('#FFD700')
            .fontSize(16)
          Text(` (${review.rating}星)`)
            .fontColor('#666')
            .margin({ left: 8 })
        }.layoutWeight(1)
      }.padding(12)

      Divider().strokeWidth(0.5).color('#eee')

      // 评价标题
      Row() {
        Text('评价标题').width(100).fontColor('#7f8c8d')
        Text(review.title).layoutWeight(1).fontColor('#2c3e50')
      }.padding(12)

      Divider().strokeWidth(0.5).color('#eee')

      // 评价内容
      Column() {
        Text('评价内容')
          .fontColor('#7f8c8d')
          .margin({bottom: 8 })
        Text(review.content)
          .fontColor('#2c3e50')
          .maxLines(10)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }.padding(12)

      Divider().strokeWidth(0.5).color('#eee')

      // 创建时间
      Row() {
        Text('创建时间').width(100).fontColor('#7f8c8d')
        Text(review.createTime.split('T')[0]).layoutWeight(1).fontColor('#95a5a6')
      }.padding(12)

      // 修改和删除按钮（仅对学生显示）
      Column() {
        Button('修改评价')
          .width('100%')
          .height(48)
          .backgroundColor('#3498db')
          .fontColor(Color.White)
          .margin({ top: 24 })
          .onClick(() => {
            this.pathStack.pushPathByName('CreateReviewPage', {
              teacherId: review.teacherId,
              reviewId: review.id
            }as GeneratedTypeLiteralInterface_1, false);
          })

        Button('删除评价')
          .width('100%')
          .height(48)
          .backgroundColor('#f8f9fa')
          .fontColor('#e74c3c')
          .border({ width: 1, color: '#e74c3c' })
          .margin({ top: 12 })
          .onClick(() => this.deleteReview(review.id))
      }
      .width('100%')
      .padding({ bottom: 24 })
    }
    .width('100%')
    .backgroundColor('#f8f9fa')
    .borderRadius(12)
    .margin({ top: 16 })
  }

  private async deleteReview(reviewId: number) {
    const success = await ReviewService.deleteReview(reviewId);
    if (success) {
      this.promptAction.showToast({ message: '评价已删除' });
      // 延迟返回上一页，让用户看到提示
      setTimeout(() => {
        this.pathStack.pop();
      }, 1000);
    } else {
      this.promptAction.showToast({ message: '删除失败，请重试', duration: 2000 });
    }
  }
}

@Builder
export function ReviewDetailPageBuilder() {
  ReviewDetailPage();
}