import { UserManagementPage } from '../features/user/UserManagementPage';
import { SuggestionManagementPage } from '../features/user/SuggestionManagementPage';
import { getAppContext } from '../entryability/EntryAbility';
import { clearAuthData } from '../utils/StorageUtil';

interface TabClass{
  text: string;
  icon: ResourceStr;
}

@Builder
export function AdminPageBuilder() {
  AdminPage();
}

export const adminTabsController: TabsController = new TabsController();

@Component
struct AdminPage {
  private pathStack: NavPathStack = new NavPathStack();
  @State currentIndex: number = 0;
  tabData: TabClass[] = [
    {text: '用户管理', icon: $r('app.media.mine_ic_profile')},
    {text: '查看建议', icon: $r('app.media.mine_ic_suggestion')}
  ];
  
  @Builder tabBuilder(item: TabClass) {
    Column({space: 5}) {
      Image(item.icon)
        .width(30)
        .height(30)
        .fillColor(Color.Black)
      Text(item.text)
        .fontSize(16)
    }
  }

  private async handleLogout() {
    const context = getAppContext();
    await clearAuthData(context);
    this.pathStack.replacePathByName('LoginPage', null, false);
  }

  build() {
    NavDestination() {
      // 主容器
      Column() {
        // 顶部导航栏
        Row() {
          Text('管理员中心')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#2c3e50')
            .layoutWeight(1)
            .margin({ left: 20 })
          
          // 退出登录按钮
          Button('退出')
            .width(60)
            .height(30)
            .backgroundColor('#e74c3c')
            .fontColor(Color.White)
            .fontSize(12)
            .borderRadius(15)
            .margin({ right: 20 })
            .onClick(() => {
              this.handleLogout();
            })
        }
        .width('100%')
        .height(60)
        .backgroundColor('#f8f9fa')
        .alignItems(VerticalAlign.Center)
        
        // 内容区域
        Tabs({ barPosition: BarPosition.Start, controller: adminTabsController }) {
          TabContent() {
            UserManagementPage()
          }
          .tabBar(this.tabBuilder(this.tabData[0]))
          TabContent() {}
          .tabBar()
          TabContent() {
            SuggestionManagementPage()
          }
          .tabBar(this.tabBuilder(this.tabData[1]))
        }
        .barMode(BarMode.Fixed)
        .barWidth(200)
        .barHeight(60)
        .cachedMaxCount(0, TabsCacheMode.CACHE_BOTH_SIDE)
        .scrollable(false)
        .onChange((index: number) => {
          this.currentIndex = index
        })
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#f8f9fa')
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
}