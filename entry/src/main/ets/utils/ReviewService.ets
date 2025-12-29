import { get, postRequest, putRequest, deleteRequest, ApiResult } from './api';

export interface Review {
  id: number;
  userId: string;
  username: string;
  teacherId: number;
  teacherName: string;
  rating: number;
  title: string;
  content: string;
  createTime: string;
}

export interface ReviewListResponse {
  total: number;
  list: Review[];
  pageNum: number;
  pageSize: number;
  size: number;
  startRow: number;
  endRow: number;
  pages: number;
  prePage: number;
  nextPage: number;
  isFirstPage: boolean;
  isLastPage: boolean;
  hasPreviousPage: boolean;
  hasNextPage: boolean;
  navigatePages: number;
  navigatePageNums: number[];
  navigateFirstPage: number;
  navigateLastPage: number;
}

export interface CreateReviewRequest {
  teacherId: number;
  rating: number;
  title: string;
  content: string;
}

export interface UpdateReviewRequest {
  rating?: number;
  title?: string;
  content?: string;
}

export class ReviewService {
  // 获取当前教师的所有评价
  static async getTeacherReviews(teacherId: number): Promise<ReviewListResponse | null> {
    try {
      const result = await get<ReviewListResponse>(`/api/review/teacher/${teacherId}`, {
        'pageNum':1,
        'pageSize':30
      });
      return result ? result.data : null;
    } catch (error) {
      console.error(`获取教师评价失败:`, error);
      return null;
    }
  }

  // 获取当前学生对指定教师的评价
  static async getMyReviewForTeacher(teacherId: number): Promise<Review | null> {
    try {
      const result = await get<Review>(`/api/review/teacher/${teacherId}/my`);
      return result ? result.data : null;
    } catch (error) {
      console.error(`获取我的评价失败:`, error);
      return null;
    }
  }

  // 获取当前用户的所有评价
  static async getUserReviews(): Promise<Review[] | null> {
    try {
      const result = await get<Review[]>('/api/review/all');
      return result ? result.data : null;
    } catch (error) {
      console.error('获取用户评价失败:', error);
      return null;
    }
  }

  // 根据ID获取评价详情
  static async getReviewById(id: number): Promise<Review | null> {
    try {
      const result = await get<Review>(`/api/review/${id}`);
      return result ? result.data : null;
    } catch (error) {
      console.error(`获取评价详情失败:`, error);
      return null;
    }
  }

  // 创建新评价
  static async createReview(request: CreateReviewRequest): Promise<Review | null> {
    try {
      const jsonBody = JSON.stringify(request);
      const result = await postRequest<Review>('/api/review', jsonBody);
      return result ? result.data : null;
    } catch (error) {
      console.error('创建评价失败:', error);
      return null;
    }
  }

  // 更新评价
  static async updateReview(id: number, request: UpdateReviewRequest): Promise<boolean> {
    try {
      const jsonBody = JSON.stringify(request);
      const result = await putRequest<null>(`/api/review/${id}`, jsonBody);
      return result?.code === 1;
    } catch (error) {
      console.error(`更新评价失败:`, error);
      return false;
    }
  }

  // 删除评价
  static async deleteReview(id: number): Promise<boolean> {
    try {
      const result = await deleteRequest<null>(`/api/review/${id}`);
      return result?.code === 1;
    } catch (error) {
      console.error(`删除评价失败:`, error);
      return false;
    }
  }
}