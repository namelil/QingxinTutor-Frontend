import { RechargeResponse } from "ets/utils/WalletService";
import { BASE_URL } from "ets/utils/api";
import web_webview from '@ohos.web.webview';
import { PromptAction } from "@kit.ArkUI";

@Builder
export function RechargeWebPayPageBuilder() {
  RechargeWebPayPage();
}

@Component
struct RechargeWebPayPage {
  private pathStack: NavPathStack = new NavPathStack();
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();
  private controller: web_webview.WebviewController = new web_webview.WebviewController();
  private payUrl: string = ''; // 从路由参数获取


  build() {
    NavDestination() {
      Column() {
        Web({
          src: this.payUrl,
          controller: this.controller
        })
          .javaScriptAccess(true)
          .width('100%')
          .height('100%')
          .onPageBegin((event: OnPageBeginEvent) => {
            const url = event.url;

            if (url.includes('/pay-success.html')) {
              this.promptAction.showToast({
                message: "充值成功",
                duration: 2000
              })
              this.pathStack.pop();
              this.pathStack.replacePathByName("WalletPage", null, false);
            } else if (url.includes('/pay-fail.html')) {
              this.promptAction.showToast({
                message: "充值失败",
                duration: 2000
              })
              this.pathStack.pop();
              this.pathStack.replacePathByName("WalletPage", null, false);
            }
          })
          .onHttpErrorReceive((event: OnHttpErrorReceiveEvent) => {
            this.pathStack.pop();
            this.pathStack.replacePathByName("WalletPage", null, false);
          })
      }
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
      const params:RechargeResponse= context.pathInfo.param as RechargeResponse;
      if (params) {
        this.payUrl = BASE_URL+params.payUrl;

      }
    })
  }
}