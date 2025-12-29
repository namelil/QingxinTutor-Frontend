import { ChatSession, ChatSessionParam, MessageService, PrivateMessage } from "ets/utils/MessageService";
import { getRole, getToken } from "ets/utils/StorageUtil";
import { getAppContext } from "ets/entryability/EntryAbility";
import { TeacherItem, TeacherService } from "../utils/TeacherService";
import { UserResult, UserService } from "../utils/UserService";
import { BASE_HOST, BASE_URL } from "../utils/api";
import { webSocket } from '@kit.NetworkKit';
import { BusinessError } from "@kit.BasicServicesKit";

@Builder
export function ChatDetailPageBuilder() {
  ChatDetailPage();
}

@Component
struct ChatDetailPage {
  private pathStack: NavPathStack = new NavPathStack();
  private context = getAppContext();
  private ws?: webSocket.WebSocket;

  @State chatSession: ChatSession | null = null;
  @State messages: PrivateMessage[] = [];
  @State currentUserRole: string = '';
  @State newMessage: string = '';
  @State isConnected: boolean = false;  // 添加连接状态
  private scroller: Scroller = new Scroller();
  @State teacher: TeacherItem|null = null;
  @State student: UserResult|null = null;


  aboutToAppear(): void {
    (async () => {
      this.currentUserRole = await getRole(this.context);
      // 不在这里连接WebSocket，因为chatSession还没有加载
    })();
  }
  
  // 页面销毁时断开WebSocket连接
  aboutToDisappear(): void {
    this.disconnectWebSocket();
  }
  
  build() {
    NavDestination() {
      Column() {
        // === 聊天消息区域 ===
        Scroll(this.scroller) {
          Column() {
            ForEach(this.messages, (msg: PrivateMessage) => {
              this.renderMessageBubble(msg);
            }, (msg: PrivateMessage) => `${msg.id}`)
          }
          .constraintSize({minHeight: '100%'})
          .width('100%')
        }
        .layoutWeight(1)
        .backgroundColor('#f8f9fa')
        .padding({ left: 10, right: 10 })
        .scrollable(ScrollDirection.Vertical)
        .edgeEffect(EdgeEffect.Spring)
        .scrollBar(BarState.Auto)
        .onAppear(() => {
          setTimeout(() => {
            this.scroller.scrollEdge(Edge.Bottom);
          }, 100);
        })

        // 删除手动连接按钮

        // === 输入框 + 发送按钮 ===
        Row() {
          TextInput({
            placeholder: '输入消息...',
            text: this.newMessage
          })
            .onChange( (value) => {
              this.newMessage = value;
            })
            .width('80%')
            .height(45)
            .borderRadius(20)
            .backgroundColor('#f8f9fa')
            .padding({ left: 16, right: 16 })

          Button('发送')
            .onClick(() => {
              if (this.newMessage.trim() && this.isConnected) {  // 检查连接状态
                this.ws?.send(JSON.stringify({
                  content: this.newMessage
                }))
                console.log('发送消息:', this.newMessage);
                this.newMessage = '';
              } else if (!this.isConnected) {
                // 如果未连接，提示用户并尝试重新连接
                console.log('WebSocket未连接，正在尝试重连...');
                if (this.chatSession) {
                  this.connectWebSocket();
                }
              }
            })
            .width(60)
            .height(45)
            .fontSize(14)
            .margin({ left: 8 })
            .backgroundColor('#3498db')
            .fontColor('#FFFFFF')
            .borderRadius(20)
        }
        .width('100%')
        .padding({ left: 10, right: 10, bottom: 10 })
        .backgroundColor('#f8f9fa')
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#f8f9fa')
    }
    .onReady(async (context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
      const params: ChatSessionParam= context.pathInfo.param as ChatSessionParam;
      if (params) {
        this.chatSession = params.chatSession;
        await this.loadMessages();
        // 在获取到chatSession后再连接WebSocket
        this.connectWebSocket();
      }
    })
  }

  private async loadMessages() {
    if (!this.chatSession) return;
    const msgs = await MessageService.getChatMessages(this.chatSession.id);
    this.messages = msgs.reverse();
    this.teacher = await TeacherService.getTeacherById(this.chatSession.teacherId);
    this.student = await UserService.getUserById(this.chatSession.studentId);
  }

  private async connectWebSocket() {
    try {
      if (this.ws && this.isConnected) return; // 如果已经连接则返回
      if (!this.chatSession) {
        console.error('chatSession is null, cannot connect WebSocket');
        return;
      }
      
      // 获取token并检查是否有效
      const token = await getToken(getAppContext());
      if (!token || token.trim() === '') {
        console.error('Token is empty, cannot connect WebSocket');
        return;
      }
      
      // 如果之前连接过，先断开
      if (this.ws) {
        this.disconnectWebSocket();
      }
      
      this.ws = webSocket.createWebSocket();
      this.ws.connect(`ws://${BASE_HOST}/ws/private-chat/${this.chatSession!.id}/message`, {
        header: {
          'Authorization': 'Bearer '+ token
        }
      })
      console.error(`ws://${BASE_HOST}/ws/private-chat/${this.chatSession!.id}/message`);
      console.error(`Authorization: Bearer ${token}`); // 添加日志以调试
      // 连接成功
      this.ws.on('open', () => {
        console.info('WebSocket connected');
        this.isConnected = true; // 更新连接状态
      });

      // 收到消息
      this.ws.on('message', (err: BusinessError<void>, value: string | ArrayBuffer) => {
        console.info(`Received: ${value}`);
        this.addMessage(JSON.parse(value as string) as PrivateMessage);
      });

      // 连接关闭
      this.ws.on('close', (err: BusinessError, value: webSocket.CloseResult) => {
        console.info(`WebSocket closed: ${value.code} - ${value.reason}`);
        this.ws = undefined;
        this.isConnected = false; // 更新连接状态
      });

      // 错误
      this.ws.on('error', (err: BusinessError) => {
        console.error(`WebSocket error: ${err.code} - ${err.message}`);
        this.isConnected = false; // 更新连接状态
      });

    } catch (error) {
      let e = error as BusinessError;
      console.error(`Failed to create WebSocket: ${e.code} - ${e.message}`);
      this.isConnected = false; // 更新连接状态
    }
  }

  private disconnectWebSocket() {
    if (this.ws) {
      const options: webSocket.WebSocketCloseOptions = {
        code: 1000,
        reason: "app disconnect"
      };
      this.ws.close(options);
      this.ws = undefined;
      this.isConnected = false; // 更新连接状态
    }
  }

  private addMessage(msg: PrivateMessage) {
    if (this.scroller.isAtEnd()) {
      this.messages = [...this.messages, msg];
      this.scroller.scrollEdge(Edge.Bottom);
    }
    else {
      this.messages = [...this.messages, msg];
    }
  }

  @Builder
  renderMessageBubble(msg: PrivateMessage) {
    Row() {
      if (this.currentUserRole !== msg.sender) {
        // 对方消息：左侧头像 + 气泡
        Image((msg.sender == 'TEACHER' ? this.teacher?.teacher.icon : this.student?.icon)
          ? BASE_URL +　'/file' +
          (msg.sender == 'TEACHER' ? this.teacher?.teacher.icon : this.student?.icon)
          : $r('app.media.ic_mine')
        )
          .width(36)
          .height(36)
          .borderRadius(18)
          .margin({ right: 8 })
          .objectFit(ImageFit.Cover)
      }

      // 消息气泡
      Text(msg.content)
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .backgroundColor(this.currentUserRole === msg.sender ? '#dcf8c6' : '#ffffff')
        .borderRadius(12)
        .fontColor(this.currentUserRole === msg.sender ? '#000000' : '#333333')
        .width('70%')
        .maxLines(100)

      if (this.currentUserRole === msg.sender) {
        Image((msg.sender == 'TEACHER' ? this.teacher?.teacher.icon : this.student?.icon)
          ? BASE_URL +　'/file' +
            (msg.sender == 'TEACHER' ? this.teacher?.teacher.icon : this.student?.icon)
          : $r('app.media.ic_mine')
        )
          .width(36)
          .height(36)
          .borderRadius(18)
          .margin({ right: 8 })
          .objectFit(ImageFit.Cover)
      }
    }
    .width('100%')
    .justifyContent(this.currentUserRole === msg.sender ? FlexAlign.End : FlexAlign.Start)
    .padding({ top: 6, bottom: 6 })
  }
}