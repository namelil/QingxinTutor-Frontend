import { TeacherIdParam ,Subject,TeacherService, TeacherItem, Teacher} from 'ets/utils/TeacherService'
import { ApiResult, BASE_URL, postRequest } from 'ets/utils/api';
import { AlertDialog, PromptAction } from "@kit.ArkUI";
import { MyDateTimeDurationDialog } from 'ets/utils/MyDateTimeDurationDialog';
import { getRole } from 'ets/utils/StorageUtil';
import { getAppContext } from 'ets/entryability/EntryAbility';
import { Review, ReviewService } from 'ets/utils/ReviewService';

@Builder
export function TeacherPageBuilder() {
  TeacherPage();
}

export interface GeneratedTypeLiteralInterface_1 {
  teacherId: number;
  reviewId?: number;
}

@Component
struct TeacherPage {
  private context = getAppContext();
  private role: string = '';
  private pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();
  @State teacherId: number = 0;
  @State teacher: TeacherItem | null = null;
  @State loading: boolean = true;
  @State error: string | null = null;
  @State activeTab: 'info' | 'comments' | 'reserve' = 'info';
  @State reviews: Review[] = [];
  @State avgRating: number = 0;
  @State myReview: Review | null = null; // 当前用户对该教师的评价

  dialogController: CustomDialogController | null = null;
  @State timeConfirmed: boolean = false;
  @State selectedDate: Date = new Date(); // 默认今天
  @State selectedHour: number = new Date().getHours();
  @State selectedMinute: number = new Date().getMinutes();
  @State durationMinutes: number = 60;   // 默认 60 分钟
  private async loadTeacher() {
    this.loading = true;
    this.error = null;
    try {
      const teacher = await TeacherService.getTeacherById(this.teacherId);
      if (teacher) {
        this.teacher = teacher;
        // 加载教师评价
        await this.loadTeacherReviews();
        // 加载当前用户对该教师的评价
        await this.loadMyReviewForTeacher();
      } else {
        this.error = '未找到该教师';
      }
    } catch (err) {
      this.error = '网络或服务器错误';
    } finally {
      this.loading = false;
    }
  }
  
  // 加载教师评价
  private async loadTeacherReviews() {
    try {
      const result = await ReviewService.getTeacherReviews(this.teacherId);
      if (result) {
        this.reviews = result.list;
        // 计算平均评分
        if (result.list && result.list.length > 0) {
          const totalRating = result.list.reduce((sum, review) => sum + review.rating, 0);
          this.avgRating = parseFloat((totalRating / result.list.length).toFixed(1));
        } else {
          this.avgRating = 0;
        }
      }
    } catch (err) {
      console.error('加载教师评价失败:', err);
    }
  }
  
  // 加载当前用户对该教师的评价
  private async loadMyReviewForTeacher() {
    try {
      const result = await ReviewService.getMyReviewForTeacher(this.teacherId);
      this.myReview = result;
    } catch (err) {
      console.error('加载我的评价失败:', err);
    }
  }
  
  aboutToAppear(): void {
    (async () => {
        this.role = await getRole(this.context);
    })();
  }

  build() {
    NavDestination() {
      if (this.loading) {
        Column() {
          Text('加载中...')
            .fontSize(18)
            .margin(20)
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else if (this.error) {
        Column() {
          Text(`加载失败: ${this.error}`)
            .fontSize(16)
            .fontColor('#e74c3c')
            .margin(20)
          Button('重试')
            .onClick(() => {
              this.loadTeacher();
            })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else if (this.teacher) {
        Scroll() {
          Column() {
            // === 顶部：头像 + 基本信息 ===
            this.buildHeader()
            // === 标签栏 ===
            this.buildTabBar()
            // === 内容区域 ===
            this.buildContent()
          }
          .width('100%')
          .padding({top:20,left:15,right:15})
          .backgroundColor('#f8f9fa')
        }

        if (this.role != 'TEACHER') {
          // TODO: 私聊按钮
        }
      } else {
        Text('未找到教师信息')
          .fontSize(18)
          .fontColor('#7f8c8d')
          .margin(20)
      }
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
      const params: TeacherIdParam = context.pathInfo.param as TeacherIdParam;
      if (params) {
        this.teacherId = params.teacherId;
        this.loadTeacher();
      }
    })

  }
  @Builder
  buildHeader() {
    Row() {
      // 头像（圆形）
      Image(this.teacher?.teacher.icon
        ? BASE_URL +　'/file' + this.teacher.teacher.icon
        : $r('app.media.ic_mine')
      )
        .width(100)
        .height(100)
        .margin({left: 25, right: 20})
        .borderRadius(40) // 圆形
        .objectFit(ImageFit.Cover)
        .backgroundColor('#f0f0f0')

      // 基本信息
      Column() {
        Text(this.teacher?.teacher.name)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .alignSelf(ItemAlign.Start)
        Text(`性别：${this.teacher?.teacher.gender === 'MALE' ? '男'
          : this.teacher?.teacher.gender === 'FEMALE' ? '女' : '未知'}`)
          .fontSize(14)
          .fontColor('#7f8c8d')
          .margin({ top: 4 })
        Text(`出生日期：${this.teacher?.teacher.birthDate}`)
          .fontSize(14)
          .fontColor('#7f8c8d')
          .margin({ top: 2 })
        Text(`教授年级：${this.teacher?.teacher.grade}`)
          .fontSize(14)
          .fontColor('#7f8c8d')
          .margin({ top: 2 })
        Text(`教授学科：${this.teacher?.subjects.map(s => s.subjectName).join('、')}`)
          .fontSize(14)
          .fontColor('#7f8c8d')
          .margin({ top: 2 })
          .lineHeight(18)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 16 })
    }
    .width('100%')
    .padding({ bottom: 16 })
    .borderColor('#eee')

  }

  // 标签栏
  @Builder
  buildTabBar() {
    Row() {
      this.tabItem('info', '详细信息');
      this.tabItem('comments', `评论 (${this.reviews.length})`);
      if (this.role != 'TEACHER')
        this.tabItem('reserve', '预约')
    }
    .margin({top:10})
    .width('100%')
    .justifyContent(FlexAlign.SpaceAround)
    .borderColor('#eee')
  }

  @Builder
  tabItem(key: 'info' | 'comments' | 'reserve', label: string) {
    Column() {
      Text(label)
        .fontSize(16)
        .fontColor(this.activeTab === key ? '#3498db' : '#7f8c8d')
        .fontWeight(this.activeTab === key ? FontWeight.Medium : FontWeight.Normal)
      if (this.activeTab === key)
        Line()
          .width(60)
          .height(3)
          .backgroundColor('#3498db')
          .margin({ top: 4 })
    }
    .width('30%')
    .onClick(() => {
      this.activeTab = key;
    })
  }

  // 内容区域
  @Builder
  buildContent() {
    if (this.activeTab === 'info') {
      this.buildInfoContent()
    } else if (this.activeTab === 'comments') {
      this.buildCommentsContent()
    } else if (this.activeTab === 'reserve') {
      this.buildReserveContent()
    }
  }

  @Builder
  buildInfoContent() {
    Column() {
      this.infoRow('电话', this.teacher!.teacher.phone)
      this.infoRow('地址', this.teacher!.teacher.address)
      this.infoRow('教学经验', this.teacher!.teacher.teachingExperience)
      this.infoRow('个人简介', this.teacher!.teacher.description, true)
    }
    .width('90%')
    .margin({ top: 16 })
  }

  @Builder
  infoRow(label: string, value: string, isMultiline: boolean = false) {
    if (value) {
      Column() {
        Text(label)
          .fontSize(18)
          .fontColor('#2c3e50')
          .alignSelf(ItemAlign.Start)
          .margin({ top: 16, bottom: 4 })

        Text(value)
          .fontSize(isMultiline ? 16 : 15)
          .fontColor('#7f8c8d')
          .alignSelf(ItemAlign.Start)
          .lineHeight(20)
          .maxLines(isMultiline ? 5 : 1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .width('100%')
    }
  }

  @Builder
  buildCommentsContent() {
    Column() {
      Row() {
        Text(`评分: ${this.avgRating.toFixed(1)}`)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#2c3e50')

        Row() {
          ForEach([1, 2, 3, 4, 5], (star: number) => {
            Text(star <= Math.round(this.avgRating) ? '★' : '☆')
              .fontSize(16)
              .fontColor(star <= Math.round(this.avgRating) ? '#FFD700' : '#CCCCCC')
          })
        }

        Text(`${this.reviews.length} 条评价`)
          .fontSize(14)
          .fontColor('#7f8c8d')
          .margin({ right: 14 })
        // 右侧：发表评论按钮
        if (this.myReview){
          Text('修改评论')
            .fontSize(14)
            .fontColor('#3498db')
            .fontWeight(FontWeight.Medium)
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .borderRadius(18)
            .backgroundColor('#ecf0f1')
            .border({ width: 1, color: '#3498db' })
            .onClick(() => {
              // 跳转到修改评论页面，传递评论ID
              this.pathStack.pushPathByName('CreateReviewPage',
                {teacherId: this.teacherId,
                  reviewId: this.myReview!.id
                }as GeneratedTypeLiteralInterface_1, false);
            })
        }else if (this.role !== 'TEACHER') {
          Text('发表评论')
            .fontSize(16)
            .fontColor('#3498db')
            .fontWeight(FontWeight.Medium)
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .borderRadius(18)
            .backgroundColor('#ecf0f1')
            .onClick(() => {
              this.pathStack.pushPathByName('CreateReviewPage',this.teacherId,false);
            })
        }
      }
      .width('100%')
      .padding({ left: 8, right: 8, top: 8, bottom: 8 })
      .backgroundColor('#f8f9fa')
      .alignItems(VerticalAlign.Center)
      .margin({ bottom: 12 })
      if (this.myReview) {
        Column() {
          Text('我的评价')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)

          Row() {
            Text(this.myReview.username)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .layoutWeight(1)
            
            // 显示星级
            Row() {
              ForEach([1, 2, 3, 4, 5], (star: number) => {
                Text(star <= this.myReview!.rating ? '★' : '☆')
                  .fontSize(16)
                  .fontColor(star <= this.myReview!.rating ? '#FFD700' : '#CCCCCC')
              })
            }
          }
          .width('100%')
          
          Text(this.myReview.title)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .margin({ top: 8, bottom: 4 })
          
          Text(this.myReview.content)
            .fontSize(14)
            .fontColor('#7f8c8d')
            .margin({ top: 4, bottom: 8 })
          
          Text(this.myReview.createTime.split('T')[0])
            .fontSize(12)
            .fontColor('#95a5a6')
            .alignSelf(ItemAlign.Start)
          }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .backgroundColor('#ecf0f1')
        .margin({ bottom: 12 })
        .borderRadius(8)
      }

      if (this.reviews.length > 0) {
        List() {
          ForEach(this.reviews, (review: Review) => {
            ListItem() {
              Column() {
                Row() {
                  Text(review.username)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .layoutWeight(1)
                  
                  // 显示星级
                  Row() {
                    ForEach([1, 2, 3, 4, 5], (star: number) => {
                      Text(star <= review.rating ? '★' : '☆')
                        .fontSize(16)
                        .fontColor(star <= review.rating ? '#FFD700' : '#CCCCCC')
                    })
                  }
                }
                .width('100%')
                
                Text(review.title)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .margin({ top: 8, bottom: 4 })
                
                Text(review.content)
                  .fontSize(14)
                  .fontColor('#7f8c8d')
                  .margin({ top: 4, bottom: 8 })
                
                Text(review.createTime.split('T')[0])
                  .fontSize(12)
                  .fontColor('#95a5a6')
                  .alignSelf(ItemAlign.Start)
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 12, bottom: 12 })
              .backgroundColor('#ecf0f1')
              .margin({ bottom: 8 })
              .borderRadius(8)
            }
          })
        }
        .height('70%')
        .divider({
          color: '#F0F0F0',
          strokeWidth: 1
        })
      } else {
        Text('暂无评论')
          .fontSize(16)
          .fontColor('#95a5a6')
          .margin({ top: 40 })
      }
    }
    .width('90%')
  }

  @Builder
  buildReserveContent() {
    Column() {
      ForEach(this.teacher!.subjects, (subject: Subject, index: number) => {
        Row() {
          Text(subject.subjectName)
            .fontSize(18)
            .fontColor('#2c3e50')
            .alignSelf(ItemAlign.Start)
            .layoutWeight(1)

          Button('预约')
            .width(80)
            .height(36)
            .fontSize(14)
            .backgroundColor('#3498db')
            .fontColor(Color.White)
            .borderRadius(18)
            .onClick(() => {
              this.dialogController = new CustomDialogController({
                builder: MyDateTimeDurationDialog({
                  selectedDate: $selectedDate,
                  selectedHour: $selectedHour,
                  selectedMinute: $selectedMinute,
                  durationMinutes: $durationMinutes,
                  timeConfirmed: $timeConfirmed,
                  teacherId: $teacherId,
                  subjectName: subject.subjectName
                }),
                customStyle: false,
                alignment: DialogAlignment.Center
              });
              this.timeConfirmed = false;
              this.dialogController.open();
            })
        }
        .width('90%')
        .margin({ bottom: 12 })
        .borderColor('#f5f5f5')
      }, (subject: Subject) => subject.id.toString())
    }
    .width('90%')
    .margin({ top: 30 })
  }

}