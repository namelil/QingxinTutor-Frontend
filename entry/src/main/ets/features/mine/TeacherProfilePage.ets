import { TeacherService, TeacherUpdateRequest, TeacherItem } from '../../utils/TeacherService';
import { BASE_URL } from '../../utils/api';
import { LengthMetrics, PromptAction } from '@kit.ArkUI';
import { picker } from '@kit.CoreFileKit';

@Builder
export function TeacherProfilePageBuilder() {
  TeacherProfilePage();
}

@Component
struct TeacherProfilePage {
  private pathStack: NavPathStack = new NavPathStack();
  private subjects: string[] = ['语文', '数学', '英语', '物理', '化学', '生物', '历史', '地理', '政治'];
  @State teacherItem: TeacherItem | null = null;
  @State isEditing: boolean = false;

  // 用于编辑的临时数据
  @State icon: string | null = null;
  @State tempPhone: string = '';
  @State tempNickname: string = '';
  @State tempName: string = '';
  @State tempGender: string = '';
  @State tempBirthDate: string = '';
  @State tempAddress: string = '';
  @State tempTeachingExperience: string = '';
  @State tempDescription: string = '';
  @State tempGrade: number = 0;
  @State selectedSubjects: string[] = [];

  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();

  aboutToAppear() {
    this.loadTeacherProfile();
  }

  private async loadTeacherProfile() {
    try {
      const result = await TeacherService.getProfile();
      if (result) {
        this.teacherItem = result;
        // 初始化编辑临时数据
        this.icon = result.teacher.icon ? BASE_URL + '/file' + result.teacher.icon : null;
        this.tempPhone = result.teacher.phone;
        this.tempNickname = result.teacher.nickname;
        this.tempName = result.teacher.name;
        this.tempGender = result.teacher.gender;
        this.tempBirthDate = result.teacher.birthDate;
        this.tempAddress = result.teacher.address;
        this.tempTeachingExperience = result.teacher.teachingExperience;
        this.tempDescription = result.teacher.description;
        this.tempGrade = result.teacher.grade;
        this.selectedSubjects = result.subjects.map(subject => subject.subjectName);
      }
    } catch (error) {
      console.error('加载教师信息失败:', error);
      this.promptAction.showToast({
        message: '加载教师信息失败'
      });
    }
  }

  private async saveTeacherProfile() {
    if (!this.teacherItem) return;

    const updateData: TeacherUpdateRequest = {
      phone: this.tempPhone,
      nickname: this.tempNickname,
      name: this.tempName,
      gender: this.tempGender,
      birthDate: this.tempBirthDate,
      address: this.tempAddress,
      teachingExperience: this.tempTeachingExperience,
      description: this.tempDescription,
      grade: this.tempGrade,
      subjectNames: this.selectedSubjects
    };

    try {
      const result = await TeacherService.updateMyProfile(updateData);
      if (result) {
        this.promptAction.showToast({
          message: '更新成功'
        });
        this.isEditing = false;
        // 重新加载数据
        this.loadTeacherProfile();
      } else {
        this.promptAction.showToast({
          message: '更新失败'
        });
      }
    } catch (error) {
      console.error('更新教师信息失败:', error);
      this.promptAction.showToast({
        message: '更新失败'
      });
    }
  }

  private formatDate(dateString: string): string {
    if (!dateString) return '';
    const date = new Date(dateString);
    return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`;
  }

  build() {
    NavDestination() {
      Column() {
        Row() {
          if (this.isEditing) {
            Text('保存')
              .fontSize(16)
              .fontColor('#3498db')
              .margin({ right: 16 })
              .onClick(() => {
                this.saveTeacherProfile();
              })
          } else {
            Text('编辑')
              .fontSize(16)
              .fontColor('#3498db')
              .margin({ right: 16 })
              .onClick(() => {
                this.isEditing = true;
              })
          }
        }
        .width('100%')
        .height(50)
        .padding({ left: 16})
        .alignItems(VerticalAlign.Center)
        .backgroundColor('#f8f9fa')

        // 头像区域
        Column() {
          Image(this.icon
            ? this.icon
            : $r('app.media.ic_mine')
          )
            .width(80)
            .height(80)
            .borderRadius(40)
            .objectFit(ImageFit.Cover)
            .margin({bottom: 10 })
            .onClick(async () => {
              if (this.isEditing) {
                this.promptAction.showToast({
                  message: '请在相册中选择新头像',
                  duration: 2000
                });
                const documentSelectOptions = new picker.DocumentSelectOptions();
                documentSelectOptions.fileSuffixFilters = [
                  'jpeg',
                  'jpg',
                  'png',
                ];
                documentSelectOptions.maxSelectNumber = 1;
                // 2. 创建选择器并打开
                const documentPicker = new picker.DocumentViewPicker();
                const result = await documentPicker.select(documentSelectOptions);
                // 3. 检查结果
                if (!result || result.length === 0) {
                  return;
                }

                const fileUri: string = result[0];
                TeacherService.updateAvatar(fileUri).then((result) => {
                  if (result && result.code == 1) {
                    this.icon = BASE_URL +　'/file' + result.data.teacher.icon;
                    this.promptAction.showToast({
                      message: '头像上传成功',
                      duration: 2000
                    });
                  } else {
                    this.promptAction.showToast({
                      message: '头像上传失败',
                      duration: 2000
                    });
                  }
                });
              }
            })
          if (this.isEditing) {
            Text('点击更换头像')
              .fontSize(14)
              .fontColor('#7f8c8d')
              .margin({ bottom: 5 })
          }
          Text(this.teacherItem?.teacher.name || '')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 5 })

          Text(`评分: ${this.teacherItem?.avgRating?.toFixed(1) || '0.0'}`)
            .fontSize(14)
            .fontColor('#7f8c8d')
        }
        .width('100%')
        .padding({ top: 10 })
        .backgroundColor('#f8f9fa')

        // 信息列表
        List() {
          // 基本信息
          ListItem() {
            this.buildInfoItem('昵称', 'tempNickname')
          }
          ListItem() {
            this.buildInfoItem('姓名', 'tempName')
          }
          ListItem() {
            this.buildInfoItem('手机号', 'tempPhone')
          }
          ListItem() {
            this.buildGenderItem()
          }
          ListItem() {
            this.buildInfoItem('生日',  'tempBirthDate')
          }
          ListItem() {
            this.buildInfoItem('地址', 'tempAddress')
          }
          ListItem() {
            this.buildGradeItem()
          }
          ListItem() {
            this.buildSubjectItem()
          }
          ListItem() {
            this.buildTeachingExperienceItem()
          }
          ListItem() {
            this.buildDescriptionItem()
          }
        }
        .padding({ left: 10, right: 10 })
        .backgroundColor('#f8f9fa')
        .height('100%')
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#f8f9fa')
    }
    .title('教师信息')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }

  @Builder
  buildInfoItem(label: string, tempField: string) {
    if (this.isEditing) {
      Row() {
        Text(label)
          .fontSize(16)
          .fontColor('#2c3e50')
          .width('25%')

        Row(){
          if (tempField === 'tempNickname') {
            TextInput({
              text: $$this.tempNickname,
              placeholder: `请输入${label}`
            })
          } else if (tempField === 'tempName') {
            TextInput({
              text: $$this.tempName,
              placeholder: `请输入${label}`
            })
          } else if (tempField === 'tempPhone') {
            TextInput({
              text: $$this.tempPhone,
              placeholder: `请输入${label}`
            })
          } else if (tempField === 'tempBirthDate') {
            TextInput({
              text: $$this.tempBirthDate,
              placeholder: `请输入${label}`
            })
          } else if (tempField === 'tempAddress') {
            TextInput({
              text: $$this.tempAddress,
              placeholder: `请输入${label}`
            })
          } else if (tempField === 'tempTeachingExperience') {
            TextInput({
              text: $$this.tempTeachingExperience,
              placeholder: `请输入${label}`
            })
          } else {
            TextInput({
              text: $$this.tempBirthDate,
              placeholder: `请输入${label}`
            })
          }
        }
        .width('75%')

      }
      .height(60)
      .alignItems(VerticalAlign.Center)
      .backgroundColor('#f8f9fa')
      .borderRadius(8)
      .padding({ left: 10, right: 10 })
      .margin({ bottom: 8 })
    } else {
      Row() {
        Text(label)
          .fontSize(16)
          .fontColor('#2c3e50')
          .width('25%')
          .margin({ left: 10 })

        Row(){
          if (tempField === 'tempNickname') {
            Text(this.tempNickname)
          } else if (tempField === 'tempName') {
            Text(this.tempName)
          } else if (tempField === 'tempPhone') {
            Text(this.tempPhone)
          } else if (tempField === 'tempBirthDate') {
            Text(this.formatDate(this.tempBirthDate))
          } else if (tempField === 'tempAddress') {
            Text(this.tempAddress)
          } else {
            Text(this.tempNickname)
          }
        }
        .width('75%')
      }
      .height(60)
      .alignItems(VerticalAlign.Center)
      .backgroundColor('#f8f9fa')
      .borderRadius(8)
      .margin({ bottom: 8 })
    }
  }

  @Builder
  buildGenderItem() {
    if (this.isEditing) {
      Row() {
        Text('性别')
          .fontSize(16)
          .fontColor('#2c3e50')
          .width('25%')

        Select([
          { value: '男' },
          { value: '女' }
        ])
          .width('75%')
          .height(40)
          .value(this.tempGender=='MALE'?'男':'女')
          .selected(this.tempGender=='MALE'? 0 : 1)
          .onSelect((index: number, value: string) => {
            if(value=='男') {
              this.tempGender = 'MALE';
            }else{
              this.tempGender='FEMALE';
            }
          })
      }
      .height(60)
      .alignItems(VerticalAlign.Center)
      .backgroundColor('#f8f9fa')
      .borderRadius(8)
      .padding({ left: 10, right: 10 })
      .margin({ bottom: 8 })
    } else {
      Row() {
        Text('性别')
          .margin({ left: 10})
          .fontSize(16)
          .fontColor('#2c3e50')
          .width('25%')

        Text(this.tempGender=='MALE'?'男':'女')
          .fontSize(16)
          .fontColor('#7f8c8d')
          .width('75%')
      }
      .height(60)
      .alignItems(VerticalAlign.Center)
      .backgroundColor('#f8f9fa')
      .borderRadius(8)
      .margin({ bottom: 8 })
    }
  }

  @Builder
  buildGradeItem() {
    if (this.isEditing) {
      Row() {
        Text('年级')
          .fontSize(16)
          .fontColor('#2c3e50')
          .width('25%')

        Select([
          { value: '1' }, { value: '2' }, { value: '3' },
          { value: '4' }, { value: '5' }, { value: '6' },
          { value: '7' }, { value: '8' }, { value: '9' },
        ])
          .width('75%')
          .height(40)
          .value(this.tempGrade.toString())
          .selected(this.tempGrade-1)
          .onSelect((index: number, value: string) => {
            this.tempGrade = parseInt(value);
          })
      }
      .height(60)
      .alignItems(VerticalAlign.Center)
      .backgroundColor('#f8f9fa')
      .borderRadius(8)
      .padding({ left: 10, right: 10 })
      .margin({ bottom: 8 })
    } else {
      Row() {
        Text('年级')
          .fontSize(16)
          .fontColor('#2c3e50')
          .width('25%')

        Text(`${this.tempGrade}年级`)
          .fontSize(16)
          .fontColor('#7f8c8d')
          .width('75%')
      }
      .height(60)
      .alignItems(VerticalAlign.Center)
      .backgroundColor('#f8f9fa')
      .borderRadius(8)
      .padding({ left: 10, right: 10 })
      .margin({ bottom: 8 })
    }
  }

  @Builder
  buildSubjectItem() {
    Row(){
      Text('学科')
        .fontSize(16)
        .fontColor('#2c3e50')
        .width('25%')
        .padding({ left: 10 })
      Scroll() {
        Row() {
          ForEach(this.subjects, (subject: string) => {
            Button(subject)
              .onClick(() => {
                if (this.isEditing){
                  if (this.selectedSubjects.includes(subject)) {
                    this.selectedSubjects = this.selectedSubjects.filter(s => s !== subject);
                  } else {
                    this.selectedSubjects.push(subject);
                  }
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
        .width(840)
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .fadingEdge(true,{fadingEdgeLength:LengthMetrics.vp(80)})
      .width('90%')
      .height(50)
    }
    .height(60)
    .alignItems(VerticalAlign.Center)
    .backgroundColor('#f8f9fa')
    .borderRadius(8)
    .margin({ bottom: 8 })
  }

  @Builder
  buildTeachingExperienceItem() {
    if (this.isEditing) {
      Column() {
        Text('教学经验')
          .fontSize(16)
          .fontColor('#2c3e50')
          .width('100%')
          .textAlign(TextAlign.Start)
          .margin({ bottom: 10 })

        TextInput({
          text: $$this.tempTeachingExperience,
          placeholder: '请输入教学经验'
        })
          .width('100%')
          .height(100)
          .borderRadius(8)
          .backgroundColor('#f8f9fa')
          .padding(8)
          .maxLines(20)
      }
      .height(140)
      .backgroundColor('#f8f9fa')
      .borderRadius(8)
      .margin({ bottom: 8 })
      .padding({ left: 10, right: 10, top: 10 })
    } else {
      Column() {
        Text('教学经验')
          .fontSize(16)
          .fontColor('#2c3e50')
          .width('100%')
          .textAlign(TextAlign.Start)
          .margin({ bottom: 10 })

        Text(this.teacherItem?.teacher.teachingExperience || '暂无介绍')
          .fontSize(14)
          .fontColor('#7f8c8d')
          .width('100%')
          .lineHeight(20)
      }
      .height(140)
      .backgroundColor('#f8f9fa')
      .borderRadius(8)
      .margin({ bottom: 8 })
      .padding({ left: 10, right: 10, top: 10 })
    }
  }
  @Builder
  buildDescriptionItem() {
    if (this.isEditing) {
      Column() {
        Text('个人简介')
          .fontSize(16)
          .fontColor('#2c3e50')
          .width('100%')
          .textAlign(TextAlign.Start)
          .margin({ bottom: 10 })

        TextInput({
          text: $$this.tempDescription,
          placeholder: '请输入个人简介'
        })
          .width('100%')
          .height(100)
          .borderRadius(8)
          .backgroundColor('#f8f9fa')
          .padding(8)
          .maxLines(20)
      }
      .height(300)
      .backgroundColor('#f8f9fa')
      .borderRadius(8)
      .margin({ bottom: 8 })
      .padding({ left: 10, right: 10, top: 10 })
    } else {
      Column() {
        Text('个人简介')
          .fontSize(16)
          .fontColor('#2c3e50')
          .width('100%')
          .textAlign(TextAlign.Start)
          .margin({ bottom: 10 })

        Text(this.teacherItem?.teacher.description || '暂无简介')
          .fontSize(14)
          .fontColor('#7f8c8d')
          .width('100%')
          .lineHeight(20)
      }
      .height(300)
      .backgroundColor('#f8f9fa')
      .borderRadius(8)
      .margin({ bottom: 8 })
      .padding({ left: 10, right: 10, top: 10 })
    }
  }
}