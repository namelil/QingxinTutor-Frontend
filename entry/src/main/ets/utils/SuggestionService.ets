import { get, postRequest, ApiResult } from './api';

export interface Suggestion {
  id: number;
  title: string;
  content: string;
  createTime: string; // ISO 8601 format
}

export interface CreateSuggestionRequest {
  title: string;
  content: string;
}

export class SuggestionService {
  // 获取所有反馈建议
  static async getAllSuggestions(): Promise<Suggestion[] | null> {
    try {
      const result = await get<Suggestion[]>('/api/feedback/all');
      return result ? result.data : null;
    } catch (error) {
      console.error('获取反馈建议失败:', error);
      return null;
    }
  }
  static async getAllAdminSuggestions(): Promise<Suggestion[] | null> {
    try {
      const result = await get<Suggestion[]>('/api/feedback/admin/all');
      return result ? result.data : null;
    } catch (error) {
      console.error('获取反馈建议失败:', error);
      return null;
    }
  }
  // 创建新反馈建议
  static async createSuggestion(request: CreateSuggestionRequest): Promise<Suggestion | null> {
    try {
      const jsonBody = JSON.stringify(request);
      const result = await postRequest<Suggestion>('/api/feedback', jsonBody);
      return result ? result.data : null;
    } catch (error) {
      console.error('创建反馈建议失败:', error);
      return null;
    }
  }
}