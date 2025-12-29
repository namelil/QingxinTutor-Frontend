import { Review, ReviewService } from 'ets/utils/ReviewService';

@Builder
export function ReviewPageBuilder() {
  ReviewPage();
}

@Component
struct ReviewPage {
  private pathStack: NavPathStack = new NavPathStack();
  @State reviews: Review[] = [];
  @State isLoading: boolean = false;
  @State error: string | null = null;
  @State isRefreshing: boolean = false;

  aboutToAppear() {
    this.loadReviews();
  }

  private async loadReviews(showLoading: boolean = true) {
    if (showLoading) {
      this.isLoading = true;
    }
    this.error = null;

    const data = await ReviewService.getUserReviews();
    if (data !== null) {
      this.reviews = data;
    } else {
      this.error = '加载评价失败';
      this.reviews = [];
    }
    this.isLoading = false;
    this.isRefreshing = false;
  }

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
            Button('重试').onClick(() => this.loadReviews(true)).margin({ top: 16 })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.reviews.length === 0 && !this.isRefreshing) {
          Column() {
            Text('暂无评价').fontSize(16).fontColor('#95a5a6').margin({ top: 100 })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          Refresh({
            refreshing: this.isRefreshing,
          }) {
            List({ space: 12 }) {
              ForEach(this.reviews, (review: Review) => {
                ListItem() {
                  Column() {
                    Row() {
                      Text(review.teacherName)
                        .fontSize(16)
                        .fontWeight(500)
                        .fontColor('#2c3e50')
                        .layoutWeight(1)

                      Row() {
                        Text(this.renderRatingStars(review.rating))
                          .fontColor('#FFD700')
                          .fontSize(12)
                      }
                    }
                    .width('100%')

                    Text(review.title)
                      .fontSize(14)
                      .fontColor('#7f8c8d')
                      .margin({ top: 4 })

                    Text(review.content)
                      .fontSize(12)
                      .fontColor('#95a5a6')
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .margin({ top: 2 })

                    Text(review.createTime.split('T')[0])
                      .fontSize(12)
                      .fontColor('#95a5a6')
                      .margin({ top: 4 })

                    Divider()
                      .margin({ top: 12 })
                      .strokeWidth(0.5)
                      .color('#e0e0e0')

                    Button('查看详情')
                      .width('100%')
                      .height(36)
                      .backgroundColor('#3498db')
                      .fontColor(Color.White)
                      .margin({ top: 8 })
                      .onClick(() => {
                        this.pathStack.pushPathByName('ReviewDetailPage', review, false);
                      })
                  }
                  .padding(16)
                  .backgroundColor('#f8f9fa')
                  .borderRadius(12)
                  .constraintSize({ minHeight: 100 })
                }
              }, (review: Review) => `${review.id}-${review.teacherId}`)
            }
            .layoutWeight(1)
            .margin({ bottom: 16 })
          }
          .onRefreshing(() => {
            this.isRefreshing = true;
            this.loadReviews(true);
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
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
}