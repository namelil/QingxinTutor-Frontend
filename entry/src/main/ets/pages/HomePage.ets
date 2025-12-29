import { TeacherIdParam, TeacherItem, TeacherService } from 'ets/utils/TeacherService'
import { tabsController } from 'ets/pages/MainPage'
import { BASE_URL } from 'ets/utils/api';
import { AppStorageV2 } from '@kit.ArkUI';

interface Subject {
  name: string;
  icon: string;
}
@Component
export struct HomePage {
  pathStack : NavPathStack = AppStorageV2.connect(NavPathStack,'navStack',()=>new NavPathStack())!
  private searchValue: string = '';
  private swiperController: SwiperController = new SwiperController();
  @State private subjects: Subject[] = [
    { name: '语文', icon: 'chinese' },
    { name: '数学', icon: 'math' },
    { name: '英语', icon: 'english' },
    { name: '物理', icon: 'physics' },
    { name: '化学', icon: 'chemistry' },
    { name: '生物', icon: 'biology' },
    { name: '历史', icon: 'history' },
    { name: '政治', icon: 'politics' },
    { name: '地理', icon: 'geography' }
  ];
  @State private excellentTeachers: TeacherItem[] = [];
  private autoPlayIntervalId: number | null = null;

  build() {
    Column() {
      // 搜索栏
      Row({space:5}) {
        Image($r('app.media.ic_top_search'))
          .width(28)
        TextInput()
          .width('85%')
          .height(40)
          .placeholderColor('#7f8c8d')
          .borderRadius(20)
          .backgroundColor('#f8f9fa')
          .padding(8)
          .fontColor('#3498db')
          .onClick(()=>{
            tabsController.changeIndex(1);
          })
          .onChange((value: string) => {
            this.searchValue = value;
          })
      }
      .onClick(() => {
        tabsController.changeIndex(1);
      })
      .width('100%')
      .padding(8)
      .backgroundColor('#EDEDED')
      .borderRadius(20)

      // 学科网格
      Grid() {
        ForEach(this.subjects, (subject: Subject) => {
          GridItem() {
            Column() {
              Image($r(`app.media.subject_ic_${subject.icon}`))
                .width(40)
                .height(40)
                .objectFit(ImageFit.Contain)
                .margin(5)
              Text(subject.name)
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor('#2c3e50')
            }
            .width(100)
            .height(80)
            // .backgroundColor(Color.White)
            .backgroundColor('#f8f9fa')
            .borderRadius(10)
            .padding(10)
            .onClick(() => {
              console.log(`点击了 ${subject.name}`);
            })
          }
          .width(80)
          .height(80)
        })
      }
      .height(280)
      .columnsTemplate('repeat(3, 1fr)')
      .rowsGap(10)
      .margin(10)
      .padding({top:15})
      // .backgroundColor('#f5f5f5')
      .backgroundColor(Color.White)

      // 热门名师标题
      Text('优秀教师')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2c3e50')
        .border({radius:40})
        .margin({left:20,top:20})
        .width('100%')

      if (this.excellentTeachers.length > 0) {
        Swiper(this.swiperController) {
          ForEach(this.excellentTeachers, (item: TeacherItem) => {
            Column() {
              Image(item.teacher.icon
                ? BASE_URL +　'/file' + item.teacher.icon
                : $r('app.media.ic_mine')
              )
                .width(120)
                .height(120)
                .border({radius:30})
                .margin({ right: 12, bottom: 20 })
                .objectFit(ImageFit.Cover)
                .onComplete(() => {})
              Text(item.teacher.name)
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2c3e50')
              Text(`科目：${item.subjects.map(s => s.subjectName).join('、')}`)
                .fontSize(14)
                .fontColor('#7f8c8d')
              Text(item.teacher.description || '暂无介绍')
                .fontSize(12)
                .fontColor('#95a5a6')
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .width('100%')
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .onClick(()=>{
              this.pathStack.pushPathByName('TeacherPage', {
                teacherId: item.teacher.id
              } as TeacherIdParam ,false);
            })
          })
        }
        .layoutWeight(1)
        .height(200)
        .interval(0)
        .loop(true)
        .indicator(true)
        .duration(500)
        .onTouch((event) => {
          if (event.type === TouchType.Down) {
            this.stopAutoPlay();
          } else if (event.type === TouchType.Up) {
            this.startAutoPlay();
          }
        })
        .onAnimationStart(() => {
          // 可选：动画开始时暂停自动播放防止冲突
          this.stopAutoPlay();
        })
        .onAnimationEnd(() => {
          // 动画结束后恢复自动播放
          this.startAutoPlay();
        })
        .backgroundColor(Color.White)
        .margin({ bottom: 10 })
        .borderRadius(12)
        .shadow({ radius: 8, color: '#00000020' })
        .padding(16)
      } else {
        Text('暂无优秀教师')
          .fontSize(14)
          .fontColor('#7f8c8d')
          .layoutWeight(1)
          .padding(20)
          .backgroundColor('#f8f9fa')
          .borderRadius(12)
      }
    }
    .width('100%')
  }

  startAutoPlay(): void {
    if (this.autoPlayIntervalId !== null || this.excellentTeachers.length <= 1) return;

    this.autoPlayIntervalId = setInterval(() => {
      // 触发 Swiper 下一页（需通过控制器）
      if (this.swiperController) {
        this.swiperController.showNext();
      }
    }, 3000); // 每3秒切换一次
  }

  stopAutoPlay(): void {
    if (this.autoPlayIntervalId !== null) {
      clearInterval(this.autoPlayIntervalId);
      this.autoPlayIntervalId = null;
    }
  }
  aboutToAppear() {
    TeacherService.getExcellentTeachers().then((result: TeacherItem[]) => {
      this.excellentTeachers = result;
      this.startAutoPlay();
    });
  }

  onPageHide(): void {
    this.stopAutoPlay();
  }
}