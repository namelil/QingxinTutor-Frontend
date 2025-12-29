import { TeacherItem, TeacherFilterParams, TeacherService, TeacherIdParam } from "ets/utils/TeacherService";
import { AppStorageV2, LengthMetrics } from "@kit.ArkUI";
import { BASE_URL } from "ets/utils/api";

@Component
export struct FindTeacherPage{
  pathStack : NavPathStack = AppStorageV2.connect(NavPathStack,'navStack',()=>new NavPathStack())!
  @State searchKeyword: string = '';
  // 筛选条件
  @State selectedSubjects: string[] = [];
  @State ageMin: number = 18;
  @State ageMax: number = 70;
  @State selectedGender: string = 'all';
  @State selectedGrade: number = 0;
  @State teacherList: TeacherItem[] = [];
  @State loading: boolean = false;
  @State isFilterExpanded: boolean = false;
  @State hasFiltersChanged: boolean = false;
  @State isMul: boolean = false;
  // 静态选项
  private subjects: string[] = ['语文', '数学', '英语', '物理', '化学', '生物', '历史', '地理', '政治'];
  private grades: number[] = [1, 2, 3, 4, 5, 6, 7, 8, 9];

  aboutToAppear(): void {
    TeacherService.getFilteredTeachers({})
      .then((list) => {
        this.teacherList = list;
      })
      .finally(() => {
        this.loading = false;
      });
  }

  build() {
    Column() {
      // === 顶部搜索栏 ===
      Row() {
        Image($r('app.media.ic_top_search'))
          .width(28)
        TextInput({
          placeholder: '请输入老师姓名、昵称等',
          text: this.searchKeyword
        })
          .onChange((value: string) => {
            this.searchKeyword = value;
          })
          .width('60%')
          .height(40)
          .padding({ right: 12 })
          .borderRadius(20)
          .backgroundColor('#f8f9fa')
          .fontColor('#3498db')

        Button('搜索')
          .onClick(() => {
            const filters: TeacherFilterParams = {
              text:this.searchKeyword,
              selectedSubjects: this.selectedSubjects,
              ageMin: this.ageMin,
              ageMax: this.ageMax,
              selectedGender: this.selectedGender,
              selectedGrade: this.selectedGrade
            };

            TeacherService.getFilteredTeachers(filters)
              .then((list) => {
                this.teacherList = list;
              })
              .finally(() => {
                this.loading = false;
              });
          })
          .margin({ left: 8 })
          .width(60)
          .height(40)
          .fontSize(14)
          .fontColor('#3498db')
          .backgroundColor(Color.Transparent)

        Image($r(`app.media.ic_filter`))
          .width(30)
          .height(30)
          .objectFit(ImageFit.Contain)
          .margin(5)
          .onClick(() => this.isFilterExpanded = !this.isFilterExpanded)
          .fillColor(this.hasFiltersChanged ? Color.Orange : Color.Black)
      }
      .width('100%')
      .padding({bottom: 12 })
      .justifyContent(FlexAlign.Center)


      // === 筛选区域 ===
      if (this.isFilterExpanded){
        Column() {
          Text('学科').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#2c3e50').width('100%').padding({ left: 16, top: 12 })
          Scroll() {
            Row() {
              ForEach(this.subjects, (subject: string) => {
                Button(subject)
                  .onClick(() => {
                    this.hasFiltersChanged = true;
                    if (this.selectedSubjects.includes(subject)) {
                      this.selectedSubjects = this.selectedSubjects.filter(s => s !== subject);
                    } else {
                      this.selectedSubjects.push(subject);
                    }
                  })
                  .backgroundColor(this.selectedSubjects.includes(subject) ? '#3498db' : '#e0e0e0')
                  .fontColor(this.selectedSubjects.includes(subject) ? '#FFFFFF' : '#333333')
                  .borderRadius(8)
                  .width(80)
                  .height(36)
                  .margin(4)
                  .fontSize(14)
              })
            }
            .width('auto')
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .fadingEdge(true,{fadingEdgeLength:LengthMetrics.vp(80)})
          .width('90%')
          .height(50)
          Row() {
            Checkbox({ name: 'is' })
              .select(this.isMul)
              .onChange((val) => this.isMul = val)
              .selectedColor('#3498db')
            Text('是否满足全部')
              .fontSize(14)
              .fontColor('#7f8c8d')
              .margin({ left: 8 })
          }
          // 年龄范围
          Text('年龄').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#2c3e50')
            .width('100%').padding({ left: 16, top: 12 })
          Row() {
            Row() {
              Text('最小年龄')
                .width('10%')
                .fontSize(14)
                .fontColor('#2c3e50')
              TextInput({ placeholder: '最小', text: this.ageMin.toString() })
                  .onChange((v: string) => {
                    if (v != '18')
                      this.hasFiltersChanged = true;
                    let num = parseInt(v);
                    if (!isNaN(num)) {
                      this.ageMin = Math.max(18, Math.min(num, this.ageMax - 1));
                    }
                  })
                  .width('10%')
                  .height(36)
                  .borderRadius(8)
                  .padding(8)
                  .margin({ right: 8 })
              // Slider({
              //   value: this.ageMin,
              //   min: 18,
              //   max: this.ageMax - 1,
              //   style: SliderStyle.OutSet
              // })
              //   .onChange((value: number) => {
              //     this.ageMin = Math.floor(value);
              //     if (value != 18)
              //       this.hasFiltersChanged = true;
              //   })
              //   .width('70%')
            }
            Row() {
              Text('最大年龄')
                .width('10%')
                .fontSize(14)
                .fontColor('#2c3e50')
              TextInput({ placeholder: '最大', text: this.ageMax.toString() })
                .onChange((v: string) => {
                  if (v != '70')
                    this.hasFiltersChanged = true;
                  let num = parseInt(v);
                  if (!isNaN(num)) {
                    this.ageMax = Math.max(this.ageMin + 1, Math.min(num, 70));
                  }
                })
                .width('10%')
                .height(36)
                .borderRadius(8)
                .padding(8)
                .margin({ right: 8 })
            }
          }

          Text('性别').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#2c3e50').width('100%').padding({ left: 16, top: 12 })
          Row() {
            Button('全部')
              .onClick(() => this.selectedGender = 'all')
              .backgroundColor(this.selectedGender === 'all' ? '#3498db' : '#e0e0e0')
              .fontColor(this.selectedGender === 'all' ? '#fff' : '#333')
              .width(80)
              .height(36)
              .margin({ right: 8 })

            Button('男')
              .onClick(() => {
                this.hasFiltersChanged = true;
                this.selectedGender = 'male'
              })
              .backgroundColor(this.selectedGender === 'male' ? '#3498db' : '#e0e0e0')
              .fontColor(this.selectedGender === 'male' ? '#fff' : '#333')
              .width(80)
              .height(36)
              .margin({ right: 8 })

            Button('女')
              .onClick(() => {
                this.hasFiltersChanged = true;
                this.selectedGender = 'female'
              })
              .backgroundColor(this.selectedGender === 'female' ? '#3498db' : '#e0e0e0')
              .fontColor(this.selectedGender === 'female' ? '#fff' : '#333')
              .width(80)
              .height(36)
          }
          .width('90%')
          .padding({ left: 16 })
          .justifyContent(FlexAlign.Center)

          // 年级（单选）
          Text('年级').fontSize(14).fontWeight(FontWeight.Bold).fontColor('#2c3e50').width('100%').padding({ left: 16, top: 12 })
          Scroll() {
            Row() {
              Button('不限')
                .onClick(() => this.selectedGrade = 0)
                .backgroundColor(this.selectedGrade === 0 ? '#3498db' : '#e0e0e0')
                .fontColor(this.selectedGrade === 0 ? '#fff' : '#333')
                .width(60)
                .height(36)
                .margin({ right: 8 })

              ForEach(this.grades, (grade: number) => {
                Button(`${grade}年级`)
                  .onClick(() => {
                    this.hasFiltersChanged = true;
                    this.selectedGrade = grade
                  })
                  .backgroundColor(this.selectedGrade === grade ? '#3498db' : '#e0e0e0')
                  .fontColor(this.selectedGrade === grade ? '#fff' : '#333')
                  .width(70)
                  .height(36)
                  .margin({ right: 8 })
              })
            }
            .width('auto')
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .fadingEdge(true,{fadingEdgeLength:LengthMetrics.vp(80)})
          .width('90%')
          .height(50)

          Row() {
            Button('重置')
              .type(ButtonType.Normal)
              .width('40%')
              .margin({right: 10})
              .height(40)
              .border({radius:25,color:'#3498db'})
              .backgroundColor('#3498db')
              .onClick(() => {
                this.resetFilters();
              })
            Button('筛选')
              .type(ButtonType.Normal)
              .width('40%')
              .margin({ left : 10})
              .height(40)
              .border({radius:25,color:'#3498db'})
              .backgroundColor('#3498db')
              .onClick(() => {
                const filters: TeacherFilterParams = {
                  text:this.searchKeyword,
                  selectedSubjects: this.selectedSubjects,
                  ageMin: this.ageMin,
                  ageMax: this.ageMax,
                  selectedGender: this.selectedGender,
                  selectedGrade: this.selectedGrade
                };

                TeacherService.getFilteredTeachers(filters)
                  .then((list) => {
                    if(this.isMul){
                      this.teacherList = [];
                    }
                    else{
                      this.teacherList = list;
                    }

                  })
                  .finally(() => {
                    this.loading = false;
                  });
              })
          }
          .width('100%')
          .backgroundColor('#fafafa')
          .margin({ top: 10 })
          .padding({ bottom: 12,left: 10, right: 10 })
          .justifyContent(FlexAlign.Center)
        }
      }


      List({ space: 10 }) {
        ForEach(this.teacherList, (item: TeacherItem, index: number) => {
          ListItem() {
            Row() {
              Image(item.teacher.icon
                ? BASE_URL +　'/file' + item.teacher.icon
                : $r('app.media.ic_mine')
              )
                .width(60)
                .height(60)
                .border({radius:30})
                .margin({ right: 12 })
                .objectFit(ImageFit.Cover)
                .onComplete(() => {}) // 防止加载失败崩溃（可选）

              Column() {
                // 姓名 + 学科
                Text(`${item.teacher.nickname} - ${item.subjects.map(s => s.subjectName).join('、')}`)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#2c3e50')
                // 年龄 | 性别
                Text(`${this.calculateAge(item.teacher.birthDate)}岁 | ${item.teacher.gender === 'MALE' ? '男' : '女'} `)
                  .fontSize(12)
                  .fontColor('#7f8c8d')
                // 擅长领域（取 teachingExperience 前 20 字，或 description）
                Text(`${item.teacher.teachingExperience.substring(0, 20)}${item.teacher.teachingExperience.length > 20 ? '...' : ''}`)
                  .fontSize(12)
                  .fontColor('#95a5a6')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)

              Image($r('app.media.ic_arrow_right'))
                .width(16)
                .height(16)
                .margin({ right: 16 })
            }
            .padding(12)
            .backgroundColor('#fff')
            .borderRadius(12)
            .onClick(()=>{
              this.pathStack.pushPathByName('TeacherPage', {
                teacherId: item.teacher.id
              } as TeacherIdParam ,false);
            })
          }
        })
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
    .padding({ top: 10 })
  }

  resetFilters() {
    this.hasFiltersChanged = false;
    this.selectedSubjects = [];
    this.ageMin = 18;
    this.ageMax = 70;
    this.selectedGender = 'all';
    this.selectedGrade = 0;
    TeacherService.getFilteredTeachers({})
      .then((list) => {
        this.teacherList = list;
      })
      .finally(() => {
        this.loading = false;
      });
  }

  calculateAge(birthDateString: string): number {
    const birthDate = new Date(birthDateString);
    const today = new Date();
    let age = today.getFullYear() - birthDate.getFullYear();
    const monthDiff = today.getMonth() - birthDate.getMonth();
    if (monthDiff < 0 || (monthDiff === 0 && today.getDate() < birthDate.getDate())) {
      age--;
    }
    return age;
  }

}