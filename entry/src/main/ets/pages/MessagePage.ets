import {ChatSession, ChatSessionParam,MessageService} from 'ets/utils/MessageService'
import { getRole } from 'ets/utils/StorageUtil';
import { getAppContext } from 'ets/entryability/EntryAbility';
import { TeacherService } from 'ets/utils/TeacherService';
import { BASE_URL } from 'ets/utils/api';
import { AppStorageV2 } from '@kit.ArkUI';
import { UserService } from '../utils/UserService';

interface ChatItemView {
  chatSession: ChatSession;
  peerId: string | number;
  peerName: string;
  peerAvatar: string | null;
}

@Component
export struct MessagePage{
  pathStack : NavPathStack = AppStorageV2.connect(NavPathStack,'navStack',()=>new NavPathStack())!
  private context = getAppContext();
  @StorageLink('refreshMessages') refreshFlag: number = 0
  @State private chatItems: ChatItemView[] = [];
  private role: string = '';


  private async loadChatSessions() {
    try {
      this.role = await getRole(this.context);
      console.log('当前角色:', this.role);

      const result = await MessageService.getAllChatSessions();
      if (!result) {
        console.error('加载聊天会话失败:');
        return;
      }

      const sessions = result;
      const items: ChatItemView[] = [];

      for (const session of sessions) {
        let peerId: string | number;
        let peerName: string;

        if (this.role === 'STUDENT') {
          peerId = session.teacherId;
          peerName = session.teacherName;
        } else {
          peerId = session.studentId;
          peerName = session.studentName;
        }

        const item: ChatItemView = {
          chatSession: session,
          peerId,
          peerName,
          peerAvatar: null
        };

        // 根据角色加载头像
        if (this.role === 'STUDENT') {
          try {
            const teacher = await TeacherService.getTeacherById(session.teacherId);
            if (teacher?.teacher?.icon) {
              item.peerAvatar = teacher.teacher.icon;
            }
          } catch (err) {
            console.warn(`获取老师头像失败 (ID: ${session.teacherId}):`, err);
          }
        } else {
          const student = await UserService.getUserById(session.studentId);
          if (student?.icon) {
            item.peerAvatar = student.icon;
          }
        }

        items.push(item);
      }

      this.chatItems = items;
    } catch (err) {
      console.error('aboutToAppear 异常:', err);
    }
  }

  aboutToAppear() {
    this.loadChatSessions();
  }

  build() {
    Column() {
      Row() {
        Column() {
          Image($r('app.media.message_ic_notice'))
            .width(24)
            .height(24)
            .margin({ bottom: 4 })
            .fillColor(Color.Black)
          Text('通知')
            .fontSize(12)
            .fontColor('#2c3e50')
        }
        .onClick(() => {
          this.pathStack.pushPathByName('NotificationPage', null, false);
        })
        .margin({ right: 16 })

        Text('消息')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#2c3e50')
          .textAlign(TextAlign.Center)
          .layoutWeight(1)
      }
      .width('100%')
      .height(60)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#f8f9fa')
      .border({
        width: 2,
        color: '#e0e0e0'
      })
      .justifyContent(FlexAlign.Center)

      // === 消息列表 ===
      List({ space: 1 }) {
        ForEach(this.chatItems, (item:ChatItemView,index:number) => {
          ListItem() {
            this.renderMessageItem(item)
          }
          .height(75)
        })
      }
      .layoutWeight(1)
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }

  @Builder renderMessageItem(item: ChatItemView) {
    Row() {
      if (item.peerAvatar) {
        Image(item.peerAvatar
          ? BASE_URL +　'/file' + item.peerAvatar
          : $r('app.media.ic_mine')
        )
          .width(50)
          .height(50)
          .margin({ right: 12 })
          .borderRadius(25) // 圆形
          .objectFit(ImageFit.Cover)
          .backgroundColor('#f0f0f0')
      } else {
        // 默认头像：首字母
        Text(item.peerName.substring(0, 1).toUpperCase())
          .width(50)
          .height(50)
          .borderRadius(25)
          .backgroundColor('#ccc')
          .textAlign(TextAlign.Center)
          .fontColor('#fff')
          .margin({ right: 12 })
      }

      // 姓名
      Text(item.peerName)
        .fontSize(16)
        .fontColor('#2c3e50')
        .layoutWeight(1)

      // 右侧可加时间/未读（目前无数据）
    }
    .padding({ left: 12, right: 12, top: 8, bottom: 8 })
    .backgroundColor('#FFFFFF')
    .onClick(() => {
      this.pathStack.pushPathByName('ChatDetailPage', {
        chatSession: item.chatSession
      } as ChatSessionParam ,false);
    })
  }
}