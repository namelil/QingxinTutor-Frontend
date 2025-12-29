import { get,ApiResult} from 'ets/utils/api';


export interface ChatSessionParam {
  chatSession: ChatSession;
}
export interface ChatSession {
  id: number;               // 聊天会话 ID（用于拼接 URL）
  studentId: string;
  studentName: string;
  teacherId: number;
  teacherName: string;
}

export interface PrivateMessage {
  id: number;
  chat: ChatSession;
  content: string;
  sender: 'STUDENT' | 'TEACHER';
  createTime: string;
}

/**
 * 获取所有聊天会话列表
 */
export class MessageService{


  static async getAllChatSessions(): Promise<ChatSession[]> {
    try {
      const result = await get<ChatSession[]>('/api/private-chat/all');
      return result ? result.data : [];
    } catch (error) {
      console.error(`获取失败`, error);
      return [];
    }
  }

  /**
   * 根据聊天会话 ID 获取消息记录
   */
  static async getChatMessages(chatId: number): Promise<PrivateMessage[]> {
    try {
      const result = await get<PrivateMessage[]>(`/api/private-chat/${chatId}/messages`);
      return result ? result.data : [];
    } catch (error) {
      console.error(`获取失败`, error);
      return [];
    }
    // return await get<PrivateMessage[]>(`/api/private-chat/${chatId}/messages`);
  }

}
