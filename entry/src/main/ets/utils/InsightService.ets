import { get, ApiResult } from './api';

export interface InsightResponse {
  aiResult: string;
}

export class InsightService {
  // 获取学习建议
  static async getRecommendLearning(): Promise<InsightResponse | null> {
    try {
      const result = await get<InsightResponse>('/api/insight/recommend-learning');
      return result ? result.data : null;
    } catch (error) {
      console.error('获取学习建议失败:', error);
      return null;
    }
  }

  // 获取排课建议
  static async getSchedulingAdvice(): Promise<InsightResponse | null> {
    try {
      const result = await get<InsightResponse>('/api/insight/scheduling-advice');
      return result ? result.data : null;
    } catch (error) {
      console.error('获取排课建议失败:', error);
      return null;
    }
  }

  // 获取反馈总结
  static async getFeedbackSummary(): Promise<InsightResponse | null> {
    try {
      const result = await get<InsightResponse>('/api/insight/feedback-summary');
      return result ? result.data : null;
    } catch (error) {
      console.error('获取反馈总结失败:', error);
      return null;
    }
  }
}