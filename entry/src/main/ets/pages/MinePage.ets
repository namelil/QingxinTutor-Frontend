import { AppStorageV2, LengthMetrics, PromptAction } from "@kit.ArkUI"
import { UserResult, UserService } from "ets/utils/UserService"
import { getAppContext } from "../entryability/EntryAbility"
import { BASE_URL } from "../utils/api"
import { getRole } from "../utils/StorageUtil"

interface userClass{
  avatar: ResourceStr
  phone: string
  name: string
}
interface quickClass{
  title: string
  icon: ResourceStr
  route: string
}
interface listClass{
  title: string
  icon: ResourceStr
  route: string
}


@Component
export struct MinePage {
  pathStack : NavPathStack = AppStorageV2.connect(NavPathStack,'navStack',()=>new NavPathStack())!
  private context = getAppContext();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();
  @State userResult: UserResult | null = null;
  @State isLoading: boolean = false;
  @State error: string | null = null;
  @State role:string = '';
  @State isRefreshing: boolean = false;
  @State quickItems: quickClass[] =[];
  @State listItems:listClass[]=[];

  aboutToAppear(): void {
    (async () => {
      this.role = await getRole(this.context);
      this.loadUserResult();
      this.loadQuickItems();
    })();
  }

  private  async loadQuickItems() {
    if (this.role === 'TEACHER') {
      this.quickItems=[
        { icon: $r('app.media.mine_ic_order'), title: '我的订单', route: 'OrderPage' },
        { icon: $r('app.media.mine_ic_profile'), title: '教师详情', route: 'TeacherProfilePage' },
        { icon: $r('app.media.mine_ic_comment'), title: '教师评价', route: 'TeacherCommentPage' }
      ];
      this.listItems=[
        { icon: $r('app.media.mine_ic_reservation'), title: '我的预约', route: 'ReservationPage' },
        { icon: $r('app.media.mine_ic_suggestion'), title: '我的建议', route:'SuggestionPage' },
        { icon: $r('app.media.mine_ic_ai'), title: 'AI学习导航', route:'InsightPage' },
        { icon: $r('app.media.mine_ic_setting'), title: '设置', route:'SettingPage' },
      ];
    } else {
      this.quickItems=[
        { icon: $r('app.media.mine_ic_order'), title: '我的订单', route: 'OrderPage' },
        { icon: $r('app.media.mine_ic_wallet'), title: '我的钱包', route: 'WalletPage' },
        { icon: $r('app.media.mine_ic_voucher'), title: '奖学券', route: 'VoucherPage' }
      ];
      this.listItems=[
        { icon: $r('app.media.mine_ic_reservation'), title: '我的预约', route: 'ReservationPage' },
        { icon: $r('app.media.mine_ic_review'), title: '我的评论' , route: 'ReviewPage'},
        { icon: $r('app.media.mine_ic_study_plan'), title: '学习计划' , route:'StudyPlanPage'},
        { icon: $r('app.media.mine_ic_suggestion'), title: '我的建议', route:'SuggestionPage' },
        { icon: $r('app.media.mine_ic_ai'), title: '智能分析', route:'InsightPage' },
        { icon: $r('app.media.mine_ic_setting'), title: '设置', route:'SettingPage' }
      ];
    }
  }

  public async loadUserResult() {
    this.isLoading = true;
    this.error = null;
    const data = await UserService.getUser();
    if (data) {
      this.userResult = data;
    } else {
      this.error = '加载用户详情失败';
    }
    this.isLoading = false;
    this.isRefreshing = false;
  }


  build() {
    Refresh({
      refreshing: this.isRefreshing,
    }) {
      Column() {
        Row() {
          Image(this.userResult?.icon
            ? BASE_URL +　'/file' + this.userResult.icon
            : $r('app.media.ic_mine')
          )
            .border({width:3,color:Color.White})
            .fillColor('#3498db')
            .objectFit(ImageFit.Cover)
            .width(70)
            .height(70)
            .margin({ left: 30, right: 30 })

          Column() {
            Text(this.userResult?.username)
              .fontSize(30)
              .fontWeight(FontWeight.Medium)
              .fontColor('#fcfef0')
              .margin({top: 6, bottom: 6})
            Text(this.userResult?.role)
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.Orange)
              .padding({left: 5, right: 5, top: 2, bottom: 2})
              .border({radius: 10, color: Color.Orange, width: 2})
          }
          .justifyContent(FlexAlign.Start)

          Text()
            .layoutWeight(1)

          Image($r('app.media.ic_arrow_right'))
            .fillColor('#fcfef0')
            .width(16)
            .height(16)
            .margin({ right: 20 })
        }
        .width('100%')
        .height(150)
        .padding({ top: 16, bottom: 16 })
        .backgroundColor('#38393a')
        .border({
          width:2,
          color:'#e0e0e0'
        })
        .onClick(async ()=>{
          await this.loadUserResult();
          globalThis.refreshMine = async () => await this.loadUserResult();
          this.pathStack.pushPathByName("ProfilePage", this.userResult, false);
        })

        Row() {
          ForEach(this.quickItems, (item: quickClass, index: number) => {
            Column() {
              Image(item.icon)
                .width(24)
                .height(24)
                .margin({ bottom: 6 })
                .fillColor(Color.Black)

              Text(item.title)
                .fontSize(14)
                .fontColor('#2c3e50')
                .textAlign(TextAlign.Center)
            }
            .width('30%')
            .height(60)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .backgroundColor('#f8f9fa')
            .borderRadius(8)
            .margin({ left: 8, right: 8, top: 16, bottom: 16 })
            .onClick(() => {
              this.pathStack.pushPathByName(item.route, null, false);
            })
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })

        // === 列表项 ===
        List() {
          ForEach(this.listItems, (item:listClass,index:number) => {
            ListItem() {
              Row() {
                Image(item.icon)
                  .width(24)
                  .height(24)
                  .margin({ left: 16, right: 12 })
                  .fillColor(Color.Black)

                Text(item.title)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#2c3e50')
                  .layoutWeight(1)

                Image($r('app.media.ic_arrow_right'))
                  .width(16)
                  .height(16)
                  .margin({ right: 16 })
              }
              .height(60)
              .padding({ top: 8, bottom: 8 })
              .backgroundColor('#f8f9fa')
              .border({
                width:2,
                color:'#e0e0e0'
              })
              .onClick(() => {
                this.pathStack.pushPathByName(item.route, null, false);
              })
            }
          })
        }
        .layoutWeight(1)
        .width('100%')
        .backgroundColor('#f8f9fa')
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#f8f9fa')
    }
    .onRefreshing(() => {
      this.isRefreshing = true;
      this.loadUserResult();
    })
    .onStateChange((status: RefreshStatus) => {
      if (status === RefreshStatus.Inactive) {
        this.isRefreshing = false;
      }
    })
  }
}