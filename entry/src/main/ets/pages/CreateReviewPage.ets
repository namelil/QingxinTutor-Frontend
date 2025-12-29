import { ReviewService, CreateReviewRequest, UpdateReviewRequest } from 'ets/utils/ReviewService';
import { TeacherService } from 'ets/utils/TeacherService';
import { PromptAction } from '@kit.ArkUI';
import { GeneratedTypeLiteralInterface_1 } from './TeacherPage';

@Builder
export function CreateReviewPageBuilder() {
  CreateReviewPage();
}


@Component
struct CreateReviewPage {
  private pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();
  
  @State teacherId: number = 0;
  @State reviewId: number | null = null; // 用于区分是创建还是修改
  @State teacherName: string = '';
  @State rating: number = 5; // 默认5星
  @State title: string = '';
  @State content: string = '';
  @State isSubmitting: boolean = false;


  private async loadTeacherInfo() {
    try {
      const teacherProfile = await TeacherService.getTeacherById(this.teacherId);
      if (teacherProfile) {
        this.teacherName = teacherProfile.teacher.name;
      }
    } catch (error) {
      console.error('获取教师信息失败:', error);
    }
  }

  // 加载现有评论数据（用于修改）
  private async loadReviewData() {
    try {
      const review = await ReviewService.getMyReviewForTeacher(this.teacherId);
      if (review) {
        this.rating = review.rating;
        this.title = review.title;
        this.content = review.content;
      }
    } catch (error) {
      console.error('加载评论数据失败:', error);
    }
  }

  private async submitReview() {
    if (!this.title.trim()) {
      this.showAlert('请输入评价标题');
      return;
    }
    
    if (!this.content.trim()) {
      this.showAlert('请输入评价内容');
      return;
    }

    this.isSubmitting = true;
    try {
      if (this.reviewId) {
        // 修改现有评论
        const request: UpdateReviewRequest = {
          rating: this.rating,
          title: this.title,
          content: this.content
        };

        const result = await ReviewService.updateReview(this.reviewId, request);
        if (result) {
          this.showAlert('评论修改成功');
          // 延迟返回，让用户看到成功提示
          setTimeout(() => {
            this.pathStack.pop();
          }, 1500);
        } else {
          this.showAlert('修改失败，请重试');
        }
      } else {
        // 创建新评论
        const request: CreateReviewRequest = {
          teacherId: this.teacherId,
          rating: this.rating,
          title: this.title,
          content: this.content
        };

        const result = await ReviewService.createReview(request);
        if (result) {
          this.showAlert('评价发布成功');
          // 延迟返回，让用户看到成功提示
          setTimeout(() => {
            this.pathStack.pop();
          }, 1500);
        } else {
          this.showAlert('发布失败，请重试');
        }
      }
    } catch (error) {
      console.error('提交评价失败:', error);
      this.showAlert('提交失败，请检查网络连接');
    } finally {
      this.isSubmitting = false;
    }
  }

  private showAlert(message: string) {
    this.promptAction.showToast({
      message: message,
      duration: 2000
    });
  }

  build() {
    NavDestination() {
      Column() {
        // 星级评分选择
        Column() {
          Text('评分')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 12 })

          Row() {
            ForEach([1, 2, 3, 4, 5], (star: number) => {
              Text(star <= this.rating ? '★' : '☆')
                .fontSize(30)
                .fontColor(star <= this.rating ? '#FFD700' : '#CCCCCC')
                .onClick(() => {
                  this.rating = star;
                })
            })
          }
          .justifyContent(FlexAlign.SpaceAround)
          .width('100%')
          .margin({ bottom: 20 })
        }
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .width('100%')
        .backgroundColor('#f8f9fa')

        // 标题输入
        Column() {
          Text('标题')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextInput({
            placeholder: '请输入评价标题',
            text: $$this.title,
          })
          .height(40)
          .fontSize(16)
          .onChange((value: string) => {
            this.title = value;
          })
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

        // 内容输入
        Column() {
          Text('内容')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextInput({
            placeholder: '请输入评价内容',
            text: $$this.content,
          })
            .height(120)
            .fontSize(16)
            .maxLines(5)
            .onChange((value: string) => {
              this.content = value;
            })
            .border({ width: 1, color: '#3498db' })
            .borderRadius(8)
            .padding({ left: 12, right: 12 })
            .backgroundColor('#f8f9fa')
            .fontColor('#3498db')
        }
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .width('100%')
        .backgroundColor('#f8f9fa')

        // 提交按钮
        Button(this.reviewId ? '修改评价' : '发布评价')
          .width('90%')
          .height(48)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .backgroundColor('#3498db')
          .borderRadius(24)
          .margin({ top: 30 })
          .enabled(!this.isSubmitting)
          .onClick(() => {
            this.submitReview();
          })

        if (this.isSubmitting) {
          LoadingProgress()
            .width(30)
            .height(30)
            .margin({ top: 20 })
        }
      }
      .width('100%')
      .height('100%')
      .padding({ top: 10 })
      .backgroundColor('#f8f9fa')
    }
    .title(this.reviewId ? '修改评价' : '发表评价')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
      const params = context.pathInfo.param as GeneratedTypeLiteralInterface_1;
      if (params && typeof params === 'object') {
        this.teacherId = params.teacherId;
        if (params.reviewId) {
          this.reviewId = params.reviewId;
        }
      } else if (typeof params === 'number') {
        this.teacherId = params;
      }
      this.loadTeacherInfo();
      // 如果是修改评论，加载现有评论数据
      if (this.reviewId) {
        this.loadReviewData();
      }
    })
  }
}