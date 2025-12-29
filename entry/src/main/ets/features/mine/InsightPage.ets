import { InsightService, InsightResponse } from 'ets/utils/InsightService';
import { getRole } from 'ets/utils/StorageUtil';
import { getAppContext } from 'ets/entryability/EntryAbility';
import { PromptAction } from '@kit.ArkUI';

@Builder
export function InsightPageBuilder() {
  InsightPage();
}

@Component
struct InsightPage {
  private pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();
  
  @State role: string = '';
  @State recommendLearning: string | null = null;
  @State schedulingAdvice: string | null = null;
  @State feedbackSummary: string | null = null;
  @State isLoading: boolean = false;
  @State error: string | null = null;
  @State isRefreshing: boolean = false;
  @State activeTab: 'learning' | 'scheduling' | 'feedback' = 'learning'; // 默认显示学习建议
  @State isGenerating: boolean = false;

  aboutToAppear() {
    this.loadUserRole();
  }

  private async loadUserRole() {
    this.isLoading = true;
    this.error = null;

    try {
      const context = getAppContext();
      this.role = await getRole(context);
      
      // 根据角色设置默认标签页
      if (this.role === 'STUDENT') {
        this.activeTab = 'learning';
      } else if (this.role === 'TEACHER') {
        this.activeTab = 'scheduling';
      }
    } catch (error) {
      console.error('加载用户角色失败:', error);
      this.error = '加载用户角色失败';
    } finally {
      this.isLoading = false;
    }
  }

  private async loadInsights() {
    if (!this.isRefreshing) {
      this.isLoading = true;
    }
    this.error = null;

    try {
      // 根据用户角色获取相应数据
      if (this.role === 'STUDENT') {
        // 学生只获取学习建议
        const learning = await InsightService.getRecommendLearning();
        this.recommendLearning = learning?.aiResult || null;
      } else if (this.role === 'TEACHER') {
        // 教师获取排课建议和反馈总结
        const scheduling = await InsightService.getSchedulingAdvice();
        const feedback = await InsightService.getFeedbackSummary();
        
        this.schedulingAdvice = scheduling?.aiResult || null;
        this.feedbackSummary = feedback?.aiResult || null;
      }
    } catch (error) {
      console.error('加载洞察数据失败:', error);
      this.error = '加载洞察数据失败';
    } finally {
      this.isLoading = false;
      this.isRefreshing = false;
    }
  }

  // 获取学习建议
  private async getRecommendLearning() {
    this.isGenerating = true;
    try {
      const learning = await InsightService.getRecommendLearning();
      this.recommendLearning = learning?.aiResult || null;
      if (!learning) {
        this.promptAction.showToast({ message: '获取学习建议失败', duration: 2000 });
      }
    } catch (error) {
      console.error('获取学习建议失败:', error);
      this.promptAction.showToast({ message: '获取学习建议失败', duration: 2000 });
    } finally {
      this.isGenerating = false;
    }
  }

  // 获取排课建议
  private async getSchedulingAdvice() {
    this.isGenerating = true;
    try {
      const scheduling = await InsightService.getSchedulingAdvice();
      this.schedulingAdvice = scheduling?.aiResult || null;
      if (!scheduling) {
        this.promptAction.showToast({ message: '获取排课建议失败', duration: 2000 });
      }
    } catch (error) {
      console.error('获取排课建议失败:', error);
      this.promptAction.showToast({ message: '获取排课建议失败', duration: 2000 });
    } finally {
      this.isGenerating = false;
    }
  }

  // 获取反馈总结
  private async getFeedbackSummary() {
    this.isGenerating = true;
    try {
      const feedback = await InsightService.getFeedbackSummary();
      this.feedbackSummary = feedback?.aiResult || null;
      if (!feedback) {
        this.promptAction.showToast({ message: '获取反馈总结失败', duration: 2000 });
      }
    } catch (error) {
      console.error('获取反馈总结失败:', error);
      this.promptAction.showToast({ message: '获取反馈总结失败', duration: 2000 });
    } finally {
      this.isGenerating = false;
    }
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
            Button('重试').onClick(() => this.loadUserRole()).margin({ top: 16 })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (!this.role) {
          Column() {
            Text('用户角色加载失败').fontSize(16).fontColor('#e74c3c').margin({ top: 20 })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          Refresh({
            refreshing: this.isRefreshing,
          }) {
            Column() {
              if (this.role === 'STUDENT') {
                Row() {
                  this.tabItem('learning', '学习建议');
                }
                .width('100%')
                .height(50)
                .justifyContent(FlexAlign.Center)
                .alignItems(VerticalAlign.Center)
                .padding({ left: 16, right: 16 })
                .backgroundColor('#f8f9fa')
                .borderRadius(8)
                .margin({ bottom: 16 })
              } else if (this.role === 'TEACHER') {
                Row() {
                  this.tabItem('scheduling', '排课建议');
                  this.tabItem('feedback', '反馈总结');
                }
                .width('100%')
                .height(50)
                .alignItems(VerticalAlign.Center)
                .padding({ left: 16, right: 16 })
                .backgroundColor('#f8f9fa')
                .borderRadius(8)
                .margin({ bottom: 16 })
              }
              this.buildInsightContent()
            }
            .layoutWeight(1)
          }
          .onRefreshing(() => {
            this.isRefreshing = true;
            this.loadInsights();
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
    .title('智能分析')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }

  @Builder
  tabItem(key: 'learning' | 'scheduling' | 'feedback', label: string) {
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
  buildInsightContent() {
    if (this.role === 'STUDENT') {
      if (this.activeTab === 'learning') {
        Column() {
          if (this.recommendLearning) {
            Text(this.recommendLearning)
              .fontSize(16)
              .fontColor('#2c3e50')
              .alignSelf(ItemAlign.Start)
              .textAlign(TextAlign.Start)
              .width('100%')
          } else {
            Text('暂无学习建议数据')
              .fontSize(16)
              .fontColor('#95a5a6')
              .alignSelf(ItemAlign.Center)
          }

          if (this.isGenerating) {
            Column() {
              LoadingProgress()
                .width(30)
                .height(30)
              Text('AI生成中...')
                .fontSize(14)
                .fontColor('#7f8c8d')
                .margin({ top: 8 })
            }
            .width('90%')
            .alignItems(HorizontalAlign.Center)
            .margin({ top: 20 })
          } else {
            Button('生成学习建议')
              .width('90%')
              .height(48)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
              .backgroundColor('#3498db')
              .borderRadius(24)
              .margin({ top: 20 })
              .enabled(!this.isGenerating)
              .onClick(() => {
                this.getRecommendLearning();
              })
          }
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#f8f9fa')
        .borderRadius(12)
      }
    } else if (this.role === 'TEACHER') {
      if (this.activeTab === 'scheduling') {
        Column() {
          if (this.schedulingAdvice) {
            Text(this.schedulingAdvice)
              .fontSize(16)
              .fontColor('#2c3e50')
              .alignSelf(ItemAlign.Start)
              .textAlign(TextAlign.Start)
              .width('100%')
          } else {
            Text('暂无排课建议数据')
              .fontSize(16)
              .fontColor('#95a5a6')
              .alignSelf(ItemAlign.Center)
          }

          // 生成排课建议按钮
          if (this.isGenerating) {
            // 显示加载状态
            Column() {
              LoadingProgress()
                .width(30)
                .height(30)
              Text('AI生成中...')
                .fontSize(14)
                .fontColor('#7f8c8d')
                .margin({ top: 8 })
            }
            .width('90%')
            .alignItems(HorizontalAlign.Center)
            .margin({ top: 20 })
          } else {
            Button('生成排课建议')
              .width('90%')
              .height(48)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
              .backgroundColor('#3498db')
              .borderRadius(24)
              .margin({ top: 20 })
              .enabled(!this.isGenerating)
              .onClick(() => {
                this.getSchedulingAdvice();
              })
          }
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#f8f9fa')
        .borderRadius(12)
      } else if (this.activeTab === 'feedback') {
        Column() {
          if (this.feedbackSummary) {
            Text(this.feedbackSummary)
              .fontSize(16)
              .fontColor('#2c3e50')
              .alignSelf(ItemAlign.Start)
              .textAlign(TextAlign.Start)
              .width('100%')
          } else {
            Text('暂无反馈总结数据')
              .fontSize(16)
              .fontColor('#95a5a6')
              .alignSelf(ItemAlign.Center)
          }

          // 生成反馈总结按钮
          if (this.isGenerating) {
            // 显示加载状态
            Column() {
              LoadingProgress()
                .width(30)
                .height(30)
              Text('AI生成中...')
                .fontSize(14)
                .fontColor('#7f8c8d')
                .margin({ top: 8 })
            }
            .width('90%')
            .alignItems(HorizontalAlign.Center)
            .margin({ top: 20 })
          } else {
            Button('生成反馈总结')
              .width('90%')
              .height(48)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
              .backgroundColor('#3498db')
              .borderRadius(24)
              .margin({ top: 20 })
              .enabled(!this.isGenerating)
              .onClick(() => {
                this.getFeedbackSummary();
              })
          }
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#f8f9fa')
        .borderRadius(12)
      }
    }
  }
}