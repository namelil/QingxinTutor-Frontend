import { get, putRequest } from "ets/utils/api";

export interface Reservation {
  id: number;
  userId: string;
  username: string;
  teacherId: number;
  teacherName: string;
  subjectName: string;
  startTime: string; // ISO 8601 格式，如 "2025-12-01T19:40:00"
  duration: number;  // 分钟
  state: 'PENDING' | 'CONFIRMED' | 'COMPLETED' | 'CANCELLED';
}

// =============== 状态枚举（可选） ===============
export type ReservationState = 'pending' | 'confirmed' | 'completed' | 'cancelled';



export class ReservationService {
  static async getReservations(state?: ReservationState): Promise<Reservation[]> {
    const params: Record<string, string> = {};
    if (state) {
      params.state = state;
    }
    try {
      const result = await get<Reservation[]>('/api/reservation',params);

      return result ? result.data : [];
    } catch (error) {
      console.error('获取预约列表失败');
      return [];
    }
  }

  static async getReservationById(id: number): Promise<Reservation | null> {
    const result = await get<Reservation>(`/api/reservation/${id}`);
    if (!result || result.code !== 1) {
      console.error(`获取预约 #${id} 失败:`, result?.message || '未知错误');
      return null;
    }
    return result.data;
  }
  static async cancelReservation(id: number): Promise<boolean> {
    const result = await putRequest<null>(`/api/reservation/${id}/cancel`);
    return result?.code === 1;
  }

  /**
   * 确认预约（仅老师）
   */
  static async confirmReservation(id: number): Promise<boolean> {
    const result = await putRequest<null>(`/api/reservation/${id}/confirm`);
    return result?.code === 1;
  }

  /**
   * 完成预约（通常学生支付后调用）
   */
  static async completeReservation(id: number): Promise<boolean> {
    const result = await putRequest<null>(`/api/reservation/${id}/complete`);
    return result?.code === 1;
  }
}