import { get, ApiResult } from './api';

// 论坛信息接口
export interface Forum {
  id: number;
  name: string;
  description: string;
  createTime: string;
}

// 论坛消息接口
export interface ForumMessage {
  id: number;
  forumId: number;
  forumName: string;
  userId: string;
  username: string;
  content: string;
  createTime: string; // ISO 8601 格式
}

export class ForumService {
  // 获取所有论坛
  static async getAllForums(): Promise<Forum[]> {
    try {
      const result = await get<Forum[]>('/api/forum/all');
      return result?.data || [];
    } catch (error) {
      console.error('获取所有论坛失败:', error);
      return [];
    }
  }

  // 根据ID获取论坛详情
  static async getForumById(id: number): Promise<Forum | null> {
    try {
      const result = await get<Forum>(`/api/forum/${id}`);
      return result?.data || null;
    } catch (error) {
      console.error(`获取论坛(ID=${id})详情失败:`, error);
      return null;
    }
  }

  // 获取用户的所有消息
  static async getUserMessages(): Promise<ForumMessage[]> {
    try {
      const result = await get<ForumMessage[]>('/api/forum/messages');
      return result?.data || [];
    } catch (error) {
      console.error('获取用户消息失败:', error);
      return [];
    }
  }

  // 根据ID获取特定消息
  static async getMessageById(id: number): Promise<ForumMessage | null> {
    try {
      const result = await get<ForumMessage>(`/api/forum/message/${id}`);
      return result?.data || null;
    } catch (error) {
      console.error(`获取消息(ID=${id})详情失败:`, error);
      return null;
    }
  }

  // 获取特定论坛的所有消息
  static async getForumMessages(forumId: number): Promise<ForumMessage[]> {
    try {
      const result = await get<ForumMessage[]>(`/api/forum/${forumId}/messages`);
      return result?.data || [];
    } catch (error) {
      console.error(`获取论坛消息(forumId=${forumId})失败:`, error);
      return [];
    }
  }
}