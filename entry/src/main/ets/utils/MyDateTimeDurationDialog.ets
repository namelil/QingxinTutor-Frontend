import { ApiResult, postRequest } from "./api";
import { ReservationRequest } from "./TeacherService";
import { PromptAction } from "@kit.ArkUI";

@CustomDialog
export struct MyDateTimeDurationDialog {
  private uiContext: UIContext = this.getUIContext();
  private promptAction: PromptAction = this.uiContext.getPromptAction();

  @Link selectedDate: Date;      // 选中的日期
  @Link selectedHour: number;    // 小时 (0-23)
  @Link selectedMinute: number;  // 分钟 (0-59)
  @Link durationMinutes: number; // 持续时间（分钟）
  @Link timeConfirmed: boolean;
  @Link teacherId: number;
  @Require subjectName: string;
  controller?: CustomDialogController;

  build() {
    Column({ space: 15 }) {
      // 日期选择器
      Row() {
        Text(`起始日期：`)
          .fontSize(16)
        Text(`${this.selectedDate.getFullYear()}/${this.selectedDate.getMonth() + 1}/${this.selectedDate.getDate()} 星期${this.selectedDate.getDay()}`)
          .fontSize(16)
          .width('70%')
          .height(40)
          .textAlign(TextAlign.Center)
          .borderRadius(20)
          .backgroundColor(Color.White)
          .onClick(() => {
            CalendarPickerDialog.show({
              start: new Date(),
              end: new Date(this.selectedDate.getFullYear() + 3, this.selectedDate.getMonth(), this.selectedDate.getDate()),
              selected: this.selectedDate,
              onAccept: (value: Date) => {
                this.selectedDate = value;
              }
            })
            })
      }
      .width('90%')
      .justifyContent(FlexAlign.Center)

      // 时间选择器（小时+分钟）
      Row() {
        Text(`起始时间：`)
          .fontSize(16)
        Text(`${this.selectedHour.toString().padStart(2, '0')}:${this.selectedMinute.toString().padStart(2, '0')}`)
          .fontSize(16)
          .width('70%')
          .height(40)
          .textAlign(TextAlign.Center)
          .borderRadius(20)
          .backgroundColor(Color.White)
          .onClick(() => {
            this.getUIContext().showTimePickerDialog({
              selected: this.selectedDate,
              start: new Date('2000-01-01T00:00:00'),
              end: new Date('2100-01-01T23:59:59'),
              onAccept: (value: TimePickerResult) => {
                if (value.hour >= 0) {
                  this.selectedHour = value.hour;
                  this.selectedMinute = value.minute;
                  this.selectedDate.setHours(value.hour, value.minute)
                }
              }
            })
          })
      }
      .width('90%')
      .justifyContent(FlexAlign.Center)

      Text(`持续时间：${this.durationMinutes} 分钟`)
        .fontSize(16)
        .margin({top : 20 })
      Slider({
        min: 30,
        max: 300,
        step: 5,
        value: this.durationMinutes
      })
        .onChange((value: number) => {
          this.durationMinutes = value;
        })
        .width('90%')

      // 操作按钮
      Row({ space: 20 }) {
        Button('取消')
          .onClick(() => {
            this.timeConfirmed = false;
            this.controller?.close();
          })
        Button('确定')
          .onClick(() => {
            this.timeConfirmed = true;
            this.handleReservation(this.subjectName)
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
    }
    .padding(20)
    .width('100%')
    .backgroundColor('#f5f5f5')
    .borderRadius(16)
  }

  private handleReservation(subjectName: string) {
    const selectedDateTime = new Date(this.selectedDate);
    selectedDateTime.setUTCHours(this.selectedHour, this.selectedMinute, 0, 0);

    postRequest<ReservationRequest>("/api/reservation", JSON.stringify({
      teacherId: this.teacherId,
      subjectName: subjectName,
      startTime: selectedDateTime.toISOString(),
      duration: this.durationMinutes
    })).then((result: ApiResult<ReservationRequest> | null) => {
      if (result && result.code == 1) {
        this.promptAction.showToast({ message: '预约成功', duration: 2000 });
        this.controller?.close();
      }
      else {
        this.promptAction.showToast({ message: result?.message, duration: 2000 });
      }
    });
  }
}