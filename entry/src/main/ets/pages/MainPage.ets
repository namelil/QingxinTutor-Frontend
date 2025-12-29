import {HomePage} from "./HomePage"
import {FindTeacherPage} from "./FindTeacherPage"
import {MessagePage} from "./MessagePage"
import {MinePage} from "./MinePage"

interface TabClass{
  text:string
  icon:ResourceStr
}
@Builder
export function MainPageBuilder() {
  MainPage();
}

export const tabsController: TabsController = new TabsController();

@Component
struct MainPage {
  private pathStack: NavPathStack = new NavPathStack();
  @State currentIndex: number = 0
  tabData: TabClass[]=[
    {text:'首页',icon: $r('app.media.ic_home')},
    {text:'找老师',icon: $r("app.media.ic_search")},
    {text:'消息',icon: $r('app.media.ic_message')},
    {text:'我的',icon: $r('app.media.ic_mine')}
  ]
  @Builder tabBuilder(item:TabClass){
    Column({space:5}){
      Image(item.icon)
        .width(24)
      Text(item.text)
        .fontSize(14)
    }
  }

  build() {
    NavDestination() {
      Tabs({ barPosition: BarPosition.End, controller: tabsController }) {
        ForEach(this.tabData,(item:TabClass,index:number)=>{
          TabContent() {
            if(index==0){
              HomePage()
            }else if(index==1){
              FindTeacherPage()
            }else if(index==2){
              MessagePage()
            }
            else{
              MinePage()
            }
          }
          .tabBar(this.tabBuilder(item))
        })

      }
      .barMode(BarMode.Fixed)
      .barHeight(60)
      .cachedMaxCount(0,TabsCacheMode.CACHE_BOTH_SIDE)
      .scrollable(false)
      .onChange((index: number) => {
        this.currentIndex = index
      })
      .width('100%')
      .height('100%')
      .backgroundColor('#f8f9fa')
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
      // const index: number = context.pathInfo.param as number;
      // if (index) {
      //   this.currentIndex = index;
      //   tabsController.changeIndex(index);
      // }
    })
    // .onNewParam((index: number) => {
    //   // this.pathStack = context.pathStack;
    //   // const index: number = context.pathInfo.param as number;
    //   if (index) {
    //     this.currentIndex = index;
    //     tabsController.changeIndex(index);
    //   }
    // })
  }
}