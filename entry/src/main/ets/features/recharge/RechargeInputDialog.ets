import { AppStorageV2, PromptAction } from "@kit.ArkUI";
import { WalletService } from "ets/utils/WalletService";


@CustomDialog
export struct RechargeInputDialog {
  pathStack : NavPathStack = AppStorageV2.connect(NavPathStack,'navStack',()=>new NavPathStack())!
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();

  @Link rechargeAmount: string;
  controller?: CustomDialogController;

  build() {
    Column() {
      Text('请输入充值金额')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .margin({ bottom: 16 })

      TextInput({ text: $$this.rechargeAmount })
        .type(InputType.Normal)
        .onChange((value: string) => {
          let v = value.replace(/[^\d.]/g, '');
          const parts = v.split('.');
          if (parts.length > 2) {
            v = parts[0] + '.' + parts[1];
          }
          if (v.startsWith('.')) {
            v = '0' + v;
          }
          if (v.length > 1 && v.startsWith('0') && v[1] !== '.') {
            v = v.replace(/^0+/, '');
            if (v === '' || v.startsWith('.')) v = '0' + v;
          }
          this.rechargeAmount = v;
        })
        .height(40)
        .border({ width: 1, color: '#ccc', style: BorderStyle.Solid })
        .margin({ bottom: 20 })

      Row() {
        Button('取消')
          .width(100)
          .onClick(() => {
            this.controller?.close();
          })

        Button('确定')
          .width(100)
          .margin({ left: 20 })
          .onClick(() => {
            const num = parseFloat(this.rechargeAmount);
            if (isNaN(num) || num <= 0) {
              this.promptAction.showToast({ message: '请输入有效的金额', duration: 2000 });
              return;
            }
            this.handleRecharge(num)
          })
      }
      .margin({ top: 24 })
    }
    .width(300)
    .padding(24)
    .borderRadius(16)
    .backgroundColor(Color.White)
  }
  private async handleRecharge(amount: number) {
    try {
      const result = await WalletService.recharge(amount);
      if (result?.code === 1 && result.data?.payUrl) {
        this.controller?.close();
        this.pathStack.pushPathByName('RechargeWebPayPage',result.data,false);
      } else {
        this.promptAction.showToast({ message: result?.message || '充值失败', duration: 2000 });
      }
    } catch (err) {
      console.error('Recharge error:', err);
      this.promptAction.showToast({ message: '网络错误，请重试', duration: 2000 });
    }
  }
}