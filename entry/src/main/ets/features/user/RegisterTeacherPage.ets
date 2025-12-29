import { ApiResult, postRequest } from 'ets/utils/api';
import { TeacherRegisterInfo,UserRegisterRequest } from 'ets/utils/TeacherService';
import { UserAuthResult } from 'ets/pages/LoginPage';
import { LengthMetrics, promptAction, PromptAction } from "@kit.ArkUI";


@Builder
export function RegisterTeacherPageBuilder() {
  RegisterTeacherPage();
}

@Component
struct RegisterTeacherPage {
  private pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();
  private genderOptions :Array<SelectOption>= [
    { value: '男'},
    { value: '女' }
  ];
  private subjects: string[] = ['语文', '数学', '英语', '物理', '化学', '生物', '历史', '地理', '政治'];
  // userRegisterRequest
  @State email: string = '';
  @State username: string = '';
  @State password: string = '';
  @State confirmPassword: string = '';
  @State code: string = '';
  @State isCounting: boolean = false; // 是否处于倒计时期间
  @State countdown: number = 60;
  // teacherInfo
  @State phone: string = '';
  @State nickname: string = '';
  @State name: string = '';
  @State gender: string = '';
  @State birthDate: string = ''; // 格式：YYYY-MM-DD
  @State address: string = '';
  @State teachingExperience: string = '';
  @State description: string = '';
  @State grade: number = 0; // 初一
  @State selectedSubjects: string[] = []; // 多选学科

  build() {
    NavDestination() {
      Scroll() {
        Column({ space: 16 }) {
          // === userRegisterRequest 部分 ===
          TextInput({ placeholder: '请输入邮箱' })
            .width('100%')
            .onChange(val => this.email = val)

          TextInput({ placeholder: '请输入用户名' })
            .width('100%')
            .onChange(val => this.username = val)

          TextInput({ placeholder: '请输入密码' })
            .type(InputType.Password)
            .width('100%')
            .onChange(val => this.password = val)

          Text('至少8位,包含大小写字母、数字和特殊字符')
            .fontColor(Color.Grey)
          TextInput({ placeholder: '请再次输入密码' })
            .type(InputType.Password)
            .width('100%')
            .onChange(val => this.confirmPassword = val)


          Row({ space: 10 }) {
            TextInput({ placeholder: '请输入验证码' })
              .layoutWeight(1)
              .onChange(val => this.code = val)

            Button(this.isCounting ? `${this.countdown}秒后重发`:'发送验证码')
              .padding(10)
              .enabled(!this.isCounting && !!this.email.trim())
              .onClick(async () => {
                if (this.email) {
                  const response = await postRequest<string>("/api/auth/send-code", JSON.stringify({
                    email: this.email,
                    purpose: "register",
                  }));
                  if (response && response.code == 1) {
                    this.promptAction.showToast({message : response.data , duration : 2000})
                    this.startCountdown();
                  } else {
                    this.promptAction.showToast({message: response?.message, duration : 2000})
                  }
                } else {
                  promptAction.openToast({ message: '请先输入邮箱' });
                }
              })
          }

          Divider().margin({ top: 16 })

          // === teacherInfo 部分 ===
          TextInput({ placeholder: '姓名（必填）' })
            .width('100%')
            .onChange(val => this.name = val)

          TextInput({ placeholder: '手机号' })
            .width('100%')
            .onChange(val => this.phone = val)

          TextInput({ placeholder: '昵称（如：小王老师）' })
            .width('100%')
            .onChange(val => this.nickname = val)

          // 性别选择
          Row() {
            Select(this.genderOptions)
              .width('70%')
              .height(48)
              .border({radius:8,width:1,color:Color.Gray})
              .backgroundColor(Color.White)
              .onSelect((index: number, value: string) => {
                if(value=='男') {
                  this.gender = 'MALE';
                }else{
                  this.gender='FEMALE';
                }

              })
            Text('性别')
              .fontSize(12)
              .fontColor('#666')
              .backgroundColor(Color.White)
              .padding({ left: 4, right: 4 })
              .position({ x: 8, y: -10 })
          }
          .margin({ bottom: 32 })

          // 出生日期（使用 DatePicker 或手动输入）
          TextInput({ placeholder: '出生日期（格式：2000-11-27）' })
            .width('100%')
            .onChange(val => this.birthDate = val)

          TextInput({ placeholder: '地址（如：江苏省镇江市）' })
            .width('100%')
            .onChange(val => this.address = val)

          TextInput({ placeholder: '教学经验（如：初中三年教学经验）' })
            .width('100%')
            .onChange(val => this.teachingExperience = val)

          TextInput({ placeholder: '个人简介（如：主攻语文，精通诗词！）' })
            .width('100%')
            .onChange(val => this.description = val)


          Row() {
            Select([
              { value: '1'}, { value: '2' }, { value: '3' },
              { value: '4' }, { value: '5' }, { value: '6' },
              { value: '7' }, { value: '8' }, { value: '9' },
            ])
              .width('70%')
              .height(48)
              .border({radius:8,width:1,color:Color.Gray})
              .backgroundColor(Color.White)
              .onSelect((index: number, value: string) => {
                this.grade=index+1;

              })
            Text('年级')
              .fontSize(12)
              .fontColor('#666')
              .backgroundColor(Color.White)
              .padding({ left: 4, right: 4 })
              .position({ x: 8, y: -10 })
          }
          .margin({ top: 8 })

          Row(){
            Text('学科')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .width(30)
              .padding({ left: 10 })
            Scroll() {
              Row() {
                ForEach(this.subjects, (subject: string) => {
                  Button(subject)
                    .onClick(() => {
                      if (this.selectedSubjects.includes(subject)) {
                        this.selectedSubjects = this.selectedSubjects.filter(s => s !== subject);
                      } else {
                        this.selectedSubjects.push(subject);
                      }
                    })
                    .backgroundColor(this.selectedSubjects.includes(subject) ? '#4CAF50' : '#e0e0e0')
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
          }

          // 注册按钮
          Button('注册')
            .type(ButtonType.Normal)
            .width('100%')
            .height(50)
            .enabled(this.isConfirmMatch())
            .border({radius:25,color:'#007AFF'})
            .backgroundColor('#007AFF')
            .fontColor(Color.White)
            .margin({ top: 24 })
            .onClick(() => {
              if (!this.email || !this.username || !this.password || !this.code || !this.name) {
                promptAction.openToast({ message: '请填写必填信息' });
                return;
              }
              if (this.selectedSubjects.length === 0) {
                promptAction.openToast({ message: '请至少选择一个教授学科' });
                return;
              }
              const userReq: UserRegisterRequest = {
                username: this.username,
                email: this.email,
                password: this.password,
                code: this.code
              };

              const teacherInfo: TeacherRegisterInfo = {
                phone: this.phone,
                nickname: this.nickname,
                name: this.name,
                gender: this.gender,
                birthDate: this.birthDate,
                address: this.address,
                teachingExperience: this.teachingExperience,
                description: this.description,
                grade: this.grade,
                subjectNames: this.selectedSubjects
              };


              postRequest<UserAuthResult>("/api/auth/register-teacher", JSON.stringify({
                userRegisterRequest: userReq,   // ← 小写开头，匹配后端字段
                teacherInfo: teacherInfo
              }))
                .then(response => {
                  if (response?.code == 1) {
                    promptAction.openToast({ message: '注册成功！' });
                    this.pathStack.pop(); // 返回上一页
                  } else {
                    promptAction.openToast({ message: response?.message || '注册失败' });
                  }
                });
            })
        }
        .padding(20)
      }
      .scrollBar(BarState.Off)
    }
    .title('教师注册')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
  private startCountdown() {
    if (this.isCounting) return; // 防止重复触发

    this.isCounting = true;
    this.countdown = 60;

    const timer = setInterval(() => {
      if (this.countdown > 0) {
        this.countdown--;
      } else {
        clearInterval(timer);
        this.isCounting = false;
      }
    }, 1000);
  }
  private isConfirmMatch(): boolean {
    return this.password === this.confirmPassword && this.password !== '';
  }
}