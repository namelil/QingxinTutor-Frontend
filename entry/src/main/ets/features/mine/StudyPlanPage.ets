import { StudyPlan, StudyPlanService } from 'ets/utils/StudyPlanService';
import { PromptAction } from '@kit.ArkUI';
import { EditStudyPlanPageParams } from './EditStudyPlanPage';

@Builder
export function StudyPlanPageBuilder() {
  StudyPlanPage();
}

@Component
struct StudyPlanPage {
  private pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();
  
  @State incompletePlans: StudyPlan[] = [];
  @State completedPlans: StudyPlan[] = [];
  @State isLoading: boolean = false;
  @State error: string | null = null;
  @State isRefreshing: boolean = false;
  @State activeTab: 'incomplete' | 'completed' = 'incomplete'; // 只保留未完成和已完成

  aboutToAppear() {
    this.loadStudyPlans();
  }

  private async loadStudyPlans(showLoading: boolean = true) {
    if (showLoading) {
      this.isLoading = true;
    }
    this.error = null;

    // 获取未完成的学习计划
    const incompleteData = await StudyPlanService.getIncompleteStudyPlans();
    // 获取已完成的学习计划
    const completedData = await StudyPlanService.getCompletedStudyPlans();

    if (incompleteData !== null && completedData !== null) {
      this.incompletePlans = incompleteData;
      this.completedPlans = completedData;
    } else {
      this.error = '加载学习计划失败';
      this.incompletePlans = [];
      this.completedPlans = [];
    }
    this.isLoading = false;
    this.isRefreshing = false;
  }

  // 格式化日期时间
  private formatDate(isoString: string): string {
    const date = new Date(isoString);
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const day = String(date.getDate()).padStart(2, '0');
    const hour = String(date.getHours()).padStart(2, '0');
    const minute = String(date.getMinutes()).padStart(2, '0');
    return `${year}-${month}-${day} ${hour}:${minute}`;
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
            Button('重试').onClick(() => this.loadStudyPlans(true)).margin({ top: 16 })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          Refresh({
            refreshing: this.isRefreshing,
          }) {
            Column() {
              // 标签页切换菜单和添加按钮
              Row() {
                Row() {
                  this.tabItem('incomplete', '未完成');
                  this.tabItem('completed', '已完成');
                }
                .width('70%')
                
                // 添加学习计划按钮
                Button('添加计划')
                  .width('30%')
                  .height(40)
                  .fontSize(16)
                  .fontColor(Color.White)
                  .backgroundColor('#1890FF')
                  .borderRadius(20)
                  .onClick(() => {
                    this.pathStack.pushPathByName('EditStudyPlanPage', { 
                      isEditing: false 
                    } as EditStudyPlanPageParams, false);
                  })
              }
              .width('100%')
              .height(50)
              .alignItems(VerticalAlign.Center)
              .padding({ left: 16, right: 16 })
              .backgroundColor('#f8f9fa')
              .borderRadius(8)
              .margin({ bottom: 16 })

              // 根据当前标签显示对应的学习计划
              this.buildStudyPlanList()
            }
            .layoutWeight(1)
          }
          .onRefreshing(() => {
            this.isRefreshing = true;
            this.loadStudyPlans(true);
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
    .title('学习计划')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }

  @Builder
  tabItem(key: 'incomplete' | 'completed', label: string) {
    Column() {
      Text(label)
        .fontSize(16)
        .fontColor(this.activeTab === key ? '#3498db' : '#7f8c8d')
        .fontWeight(this.activeTab === key ? FontWeight.Medium : FontWeight.Normal)
      if (this.activeTab === key)
        Line()
          .width('80%')
          .height(3)
          .backgroundColor('#3498db')
          .margin({ top: 4 })
    }
    .width('50%')
    .onClick(() => {
      this.activeTab = key;
    })
  }

  @Builder
  buildStudyPlanList() {
    if (this.activeTab === 'incomplete') {
      // 只显示未完成的学习计划
      if (this.incompletePlans.length > 0) {
        List({ space: 12 }) {
          ForEach(this.incompletePlans, (plan: StudyPlan) => {
            ListItem() {
              this.buildStudyPlanItem(plan, false);
            }
          }, (plan: StudyPlan) => `${plan.id}`)
        }
        .layoutWeight(1)
      } else {
        Column() {
          Text('暂无未完成的学习计划').fontSize(16).fontColor('#95a5a6').margin({ top: 100 })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      }
    } else if (this.activeTab === 'completed') {
      // 只显示已完成的学习计划
      if (this.completedPlans.length > 0) {
        List({ space: 12 }) {
          ForEach(this.completedPlans, (plan: StudyPlan) => {
            ListItem() {
              this.buildStudyPlanItem(plan, true);
            }
          }, (plan: StudyPlan) => `${plan.id}`)
        }
        .layoutWeight(1)
      } else {
        Column() {
          Text('暂无已完成的学习计划').fontSize(16).fontColor('#95a5a6').margin({ top: 100 })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      }
    }
  }

  @Builder
  buildStudyPlanItem(plan: StudyPlan, isCompleted: boolean) {
    Column() {
      Row() {
        Column() {
          Row() {
            Text(plan.subjectName)
              .fontSize(16)
              .fontWeight(500)
              .fontColor('#2c3e50')
              .layoutWeight(1)
            
            if (isCompleted) {
              Text('✓')
                .fontSize(16)
                .fontColor('#4CAF50')
                .fontWeight(FontWeight.Bold)
            } else {
              Text('○')
                .fontSize(16)
                .fontColor('#FF9800')
                .fontWeight(FontWeight.Bold)
            }
          }
          .width('100%')

          Text(plan.title)
            .fontSize(14)
            .fontColor('#7f8c8d')
            .margin({ top: 4 })

          Text(plan.content)
            .fontSize(12)
            .fontColor('#95a5a6')
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 2 })

          Row() {
            Text(`目标完成时间: ${this.formatDate(plan.targetCompletionTime)}`)
              .fontSize(12)
              .fontColor('#95a5a6')
              .layoutWeight(1)
          }
          .margin({ top: 4 })

          Row() {
            Text(`提醒时间: ${this.formatDate(plan.reminderTime)}`)
              .fontSize(12)
              .fontColor('#95a5a6')
              .layoutWeight(1)
          }
          .margin({ top: 2 })
        }
        .layoutWeight(1)  // 给左侧内容分配更多空间

        Column() {
          // 完成/未完成按钮
          if (!isCompleted) {
            Button('完成')
              .width(60)
              .height(30)
              .fontSize(12)
              .backgroundColor('#4CAF50')
              .fontColor(Color.White)
              .borderRadius(15)
              .margin({ bottom: 8 })
              .onClick(() => {
                this.markAsComplete(plan.id);
              })
          } else {
            Text('已完成')
              .fontSize(12)
              .fontColor('#4CAF50')
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .backgroundColor('#E8F5E8')
              .borderRadius(12)
          }

          // 修改按钮 - 只在未完成的计划中显示
          if (!isCompleted) {
            Button('修改')
              .width(60)
              .height(30)
              .fontSize(12)
              .backgroundColor('#2196F3')
              .fontColor(Color.White)
              .borderRadius(15)
              .margin({ bottom: 8 })
              .onClick(() => {
                // 跳转到修改页面，传递整个计划对象
                this.pathStack.pushPathByName('EditStudyPlanPage', { 
                  plan: plan,
                  isEditing: true 
                } as EditStudyPlanPageParams, false);
              })
          } else {
            // 已完成的计划不显示修改按钮，但保留空间占位
            Text('')
              .width(60)
              .height(30)
          }

          // 删除按钮
          Button('删除')
            .width(60)
            .height(30)
            .fontSize(12)
            .backgroundColor('#F44336')
            .fontColor(Color.White)
            .borderRadius(15)
            .onClick(() => {
              this.deleteStudyPlan(plan.id);
            })
        }
        .width(80)  // 设置右侧按钮列固定宽度
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')

      Divider()
        .margin({ top: 12 })
        .strokeWidth(0.5)
        .color('#e0e0e0')
    }
    .padding(16)
    .backgroundColor('#f8f9fa')
    .borderRadius(12)
    .constraintSize({ minHeight: 120 })
  }

  private async markAsComplete(planId: number) {
    const success = await StudyPlanService.markAsComplete(planId);
    if (success) {
      this.promptAction.showToast({ message: '已标记为完成', duration: 2000 });
      this.loadStudyPlans(false);
    } else {
      this.promptAction.showToast({ message: '操作失败，请重试', duration: 2000 });
    }
  }

  private async deleteStudyPlan(planId: number) {
    const success = await StudyPlanService.deleteStudyPlan(planId);
    if (success) {
      this.promptAction.showToast({ message: '已删除', duration: 2000 });
      // 重新加载数据
      this.loadStudyPlans(false);
    } else {
      this.promptAction.showToast({ message: '删除失败，请重试', duration: 2000 });
    }
  }
}