import { StudyPlan, StudyPlanService, CreateStudyPlanRequest, UpdateStudyPlanRequest } from 'ets/utils/StudyPlanService';
import { PromptAction } from '@kit.ArkUI';

export interface EditStudyPlanPageParams {
  plan?: StudyPlan;
  isEditing?: boolean;
}

@Builder
export function EditStudyPlanPageBuilder() {
  EditStudyPlanPage();
}

@Component
struct EditStudyPlanPage {
  private pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();
  
  @State plan: StudyPlan | null = null;
  @State isEditing: boolean = false;
  @State subjectName: string = '';
  @State title: string = '';
  @State content: string = '';
  @State targetCompletionTime: string = new Date().toISOString().slice(0, 16);
  @State reminderTime: string = new Date().toISOString().slice(0, 16);
  @State isSubmitting: boolean = false;

  private async submitStudyPlan() {
    if (!this.subjectName.trim()) {
      this.promptAction.showToast({ message: '请选择科目', duration: 2000 });
      return;
    }
    
    if (!this.title.trim()) {
      this.promptAction.showToast({ message: '请输入计划标题', duration: 2000 });
      return;
    }
    
    if (!this.content.trim()) {
      this.promptAction.showToast({ message: '请输入计划内容', duration: 2000 });
      return;
    }

    this.isSubmitting = true;
    
    try {
      if (this.isEditing && this.plan) {
        // 更新现有学习计划
        const request: UpdateStudyPlanRequest = {
          subjectName: this.subjectName,
          title: this.title,
          content: this.content,
          targetCompletionTime: this.targetCompletionTime,
          reminderTime: this.reminderTime
        };

        const result = await StudyPlanService.updateStudyPlan(this.plan.id, request);
        if (result) {
          this.promptAction.showToast({ message: '修改成功', duration: 2000 });
          setTimeout(() => {
            this.pathStack.pop();
          }, 1500);
        } else {
          this.promptAction.showToast({ message: '修改失败，请重试', duration: 2000 });
        }
      } else {
        // 创建新学习计划
        const request: CreateStudyPlanRequest = {
          subjectName: this.subjectName,
          title: this.title,
          content: this.content,
          targetCompletionTime: this.targetCompletionTime,
          reminderTime: this.reminderTime
        };

        const result = await StudyPlanService.createStudyPlan(request);
        if (result) {
          this.promptAction.showToast({ message: '创建成功', duration: 2000 });
          setTimeout(() => {
            this.pathStack.pop();
          }, 1500);
        } else {
          this.promptAction.showToast({ message: '创建失败，请重试', duration: 2000 });
        }
      }
    } catch (error) {
      console.error('提交学习计划失败:', error);
      this.promptAction.showToast({ message: '提交失败，请检查网络连接', duration: 2000 });
    } finally {
      this.isSubmitting = false;
    }
  }

  build() {
    NavDestination() {
      Column() {
        // 科目名称选择
        Column() {
          Text('科目名称')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          Select([
            { value: '语文' }, { value: '数学' }, { value: '英语' },
            { value: '物理' }, { value: '化学' }, { value: '生物' },
            { value: '历史' }, { value: '地理' }, { value: '政治' },
          ])
            .width('100%')
            .height(40)
            .value(this.subjectName)
            .onSelect((index: number, value: string) => {
              this.subjectName = value;
            })
            .border({
              width: 1,
              color: '#E0E0E0'
            })
            .borderRadius(8)
        }
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .width('100%')
        .backgroundColor('#f8f9fa')

        // 计划标题输入
        Column() {
          Text('计划标题')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextInput({
            placeholder: '请输入计划标题',
            text: $$this.title,
          })
          .height(40)
          .fontSize(16)
          .border({
            width: 1,
            color: '#3498db'
          })
          .borderRadius(8)
          .backgroundColor('#f8f9fa')
          .fontColor('#3498db')
          .padding({ left: 12, right: 12 })
        }
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .width('100%')
        .backgroundColor('#f8f9fa')

        // 计划内容输入
        Column() {
          Text('计划内容')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextInput({
            placeholder: '请输入计划内容',
            text: $$this.content,
          })
          .height(80)
          .fontSize(16)
          .maxLines(5)
          .border({ width: 1, color: '#3498db' })
          .borderRadius(8)
          .padding({ left: 12, right: 12 })
          .backgroundColor('#f8f9fa')
          .fontColor('#3498db')
        }
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .width('100%')
        .backgroundColor('#f8f9fa')

        // 目标完成时间
        Column() {
          Text('目标完成时间')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextInput({
            placeholder: '请输入目标完成时间 (YYYY-MM-DDTHH:mm:ss)',
            text: $$this.targetCompletionTime,
          })
          .height(40)
          .fontSize(14)
          .border({
            width: 1,
            color: '#3498db'
          })
          .borderRadius(8)
          .backgroundColor('#f8f9fa')
          .fontColor('#3498db')
          .padding({ left: 12, right: 12 })
        }
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .width('100%')
        .backgroundColor('#f8f9fa')

        // 提醒时间
        Column() {
          Text('提醒时间')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextInput({
            placeholder: '请输入提醒时间 (YYYY-MM-DDTHH:mm:ss)',
            text: $$this.reminderTime,
          })
          .height(40)
          .fontSize(14)
          .border({
            width: 1,
            color: '#3498db'
          })
          .borderRadius(8)
          .backgroundColor('#f8f9fa')
          .fontColor('#3498db')
          .padding({ left: 12, right: 12 })
        }
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .width('100%')
        .backgroundColor('#f8f9fa')

        // 提交按钮
        Button(this.isEditing ? '修改计划' : '创建计划')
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
            this.submitStudyPlan();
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
    .title(this.isEditing ? '修改学习计划' : '创建学习计划')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
      const params = context.pathInfo.param as EditStudyPlanPageParams;
      if (params) {
        if (params.plan) {
          this.plan = params.plan;
          this.isEditing = params.isEditing ?? true;
        } else {
          this.isEditing = params.isEditing ?? false;
        }
      }
      if (this.isEditing && this.plan) {
        this.subjectName = this.plan.subjectName;
        this.title = this.plan.title;
        this.content = this.plan.content;
        this.targetCompletionTime = this.plan.targetCompletionTime;
        this.reminderTime = this.plan.reminderTime;
      }
    })
  }
}