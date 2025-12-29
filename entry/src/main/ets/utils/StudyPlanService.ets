import { get, postRequest, putRequest, deleteRequest, ApiResult } from './api';
import { PromptAction } from '@kit.ArkUI';

export interface StudyPlan {
  id: number;
  subjectName: string;
  title: string;
  content: string;
  targetCompletionTime: string; // ISO 8601 format
  reminderTime: string; // ISO 8601 format
  completed: boolean;
}

export interface CreateStudyPlanRequest {
  subjectName: string;
  title: string;
  content: string;
  targetCompletionTime: string; // ISO 8601 format
  reminderTime: string; // ISO 8601 format
}

export interface UpdateStudyPlanRequest {
  subjectName?: string;
  title?: string;
  content?: string;
  targetCompletionTime?: string; // ISO 8601 format
  reminderTime?: string; // ISO 8601 format
}

export class StudyPlanService {
  // 获取所有学习计划
  static async getAllStudyPlans(subjectName?: string, completed?: boolean): Promise<StudyPlan[] | null> {
    try {
      const params: Record<string, string> = {};
      if (subjectName !== undefined) {
        params.subjectName = subjectName;
      }
      if (completed !== undefined) {
        params.completed = completed.toString();
      }
      
      const result = await get<StudyPlan[]>('/api/study-plan/all', params);
      return result ? result.data : null;
    } catch (error) {
      console.error('获取学习计划失败:', error);
      return null;
    }
  }

  // 获取未完成的学习计划
  static async getIncompleteStudyPlans(): Promise<StudyPlan[] | null> {
    return await StudyPlanService.getAllStudyPlans(undefined, false);
  }

  // 获取已完成的学习计划
  static async getCompletedStudyPlans(): Promise<StudyPlan[] | null> {
    return await StudyPlanService.getAllStudyPlans(undefined, true);
  }

  // 创建新学习计划
  static async createStudyPlan(request: CreateStudyPlanRequest): Promise<StudyPlan | null> {
    try {
      const jsonBody = JSON.stringify(request);
      const result = await postRequest<StudyPlan>('/api/study-plan', jsonBody);
      return result ? result.data : null;
    } catch (error) {
      console.error('创建学习计划失败:', error);
      return null;
    }
  }

  // 更新学习计划
  static async updateStudyPlan(id: number, request: UpdateStudyPlanRequest): Promise<StudyPlan | null> {
    try {
      const jsonBody = JSON.stringify(request);
      const result = await putRequest<StudyPlan>(`/api/study-plan/${id}`, jsonBody);
      return result ? result.data : null;
    } catch (error) {
      console.error(`更新学习计划失败:`, error);
      return null;
    }
  }

  // 标记学习计划为完成
  static async markAsComplete(id: number): Promise<boolean> {
    try {
      const result = await putRequest<null>(`/api/study-plan/${id}/complete`);
      return result?.code === 1;
    } catch (error) {
      console.error(`标记学习计划为完成失败:`, error);
      return false;
    }
  }

  // 删除学习计划
  static async deleteStudyPlan(id: number): Promise<boolean> {
    try {
      const result = await deleteRequest<null>(`/api/study-plan/${id}`);
      return result?.code === 1;
    } catch (error) {
      console.error(`删除学习计划失败:`, error);
      return false;
    }
  }
}