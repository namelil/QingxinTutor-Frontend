import { Review, ReviewService } from 'ets/utils/ReviewService';
import { TeacherService } from 'ets/utils/TeacherService';
import { PromptAction } from '@kit.ArkUI';


@Builder
export function TeacherCommentPageBuilder() {
  TeacherCommentPage();
}

@Component
struct TeacherCommentPage {
  private pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();

  @State isLoading: boolean = false;
  @State hasError: boolean = false;
  @State teacherId: number = 0;
  @State reviews: Review[] = [];

  aboutToAppear() {
    this.loadTeacherReviews();
  }

  // 加载教师评价
  private async loadTeacherReviews() {
    this.isLoading = true;
    this.hasError = false;
    
    try {
      // 获取当前教师ID
      const teacherProfile = await TeacherService.getProfile();
      if (teacherProfile && teacherProfile.teacher) {
        this.teacherId = teacherProfile.teacher.id;
        // 获取评价列表
        const result = await ReviewService.getTeacherReviews(this.teacherId); // 获取所有评价
        if (result) {
          this.reviews = result.list;

        } else {
          this.hasError = true;
        }
      } else {
        this.hasError = true;
      }
    } catch (error) {
      console.error('加载教师评价失败:', error);
      this.hasError = true;
    }
    finally {
      this.isLoading = false;
    }
  }

  // 计算平均评分
  private getAverageRating(): number {
    if (this.reviews.length === 0) {
      return 0;
    }
    
    const totalRating = this.reviews.reduce((sum, review) => sum + review.rating, 0);
    return parseFloat((totalRating / this.reviews.length).toFixed(1));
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
        if (this.isLoading) {
          LoadingProgress()
            .width(40)
            .height(40)
            .margin({ top: 50})
        } else if (this.hasError) {
          Column() {
            Text('加载失败')
              .fontSize(16)
              .fontColor('#2c3e50')
              .margin({ bottom: 8 })
            Text('请稍后重试')
              .fontSize(14)
              .fontColor('#95a5a6')
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else {
          List() {
            ListItem() {
              // 评价统计头部
              Column() {
                Row() {
                  Text('平均评分')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .layoutWeight(1)
                  
                  Text(this.getAverageRating().toString())
                    .fontSize(24)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#FF6B35')
                }
                .width('100%')
                .padding({ bottom: 12 })
                
                Row() {
                  Text(this.renderRatingStars(Math.round(this.getAverageRating())))
                    .fontColor('#FFD700')
                    .fontSize(18)
                  Text(` (${this.reviews.length} 条评价)`)
                    .fontSize(14)
                    .fontColor('#666666')
                    .margin({ left: 8 })
                }
                .width('100%')
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 16, bottom: 16 })
              .backgroundColor('#f8f9fa')
              .margin({ bottom: 12 })
            }
            
            ForEach(this.reviews, (item: Review) => {
              ListItem() {
                Column() {
                  Row() {
                    Text(item.username)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .layoutWeight(1)
                    
                    Text(this.renderRatingStars(item.rating))
                      .fontColor('#FFD700')
                      .fontSize(16)
                  }
                  .width('100%')
                  
                  Text(item.title)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .margin({ top: 8, bottom: 4 })
                  
                  Text(item.content)
                    .fontSize(14)
                    .fontColor('#7f8c8d')
                    .margin({ top: 4, bottom: 8 })
                  
                  Text(item.createTime.split('T')[0])
                    .fontSize(12)
                    .fontColor('#95a5a6')
                    .alignSelf(ItemAlign.Start)
                }
                .width('100%')
                .padding({ left: 16, right: 16, top: 12, bottom: 12 })
                .backgroundColor('#f8f9fa')
              }
            })
          }
          .width('100%')
          .height('100%')
          .divider({
            color: '#F0F0F0',
            strokeWidth: 1,
          })
          
          if (this.reviews.length === 0) {
            Column() {
              Text('暂无评价')
                .fontSize(16)
                .fontColor('#95a5a6')
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          }
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#f8f9fa')
    }
    .title('学生评价')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
}