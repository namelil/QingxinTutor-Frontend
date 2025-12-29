import { get,postRequest,ApiResult,putRequest, postFile } from 'ets/utils/api';

export interface PageInfo<T> {
  total: number,
  list: T,
  pageNum: number
}

export interface Subject {
  id: number;
  subjectName: string;
  description: string;
}
export interface UserRegisterRequest{
  username: string,
  email: string,
  password: string,
  code: string
}
export interface TeacherRegisterInfo{
  phone: string,
  nickname: string,
  name: string,
  gender: string,
  birthDate: string,
  address: string,
  teachingExperience: string,
  description: string,
  grade: number,
  subjectNames: string[]
}

export interface Teacher {
  id: number;
  userId: string;
  phone: string;
  nickname: string;
  name: string;
  gender: string;
  birthDate: string;
  icon: string | null;
  address: string;
  teachingExperience: string;
  description: string;
  grade: number;
}

export interface TeacherUpdateRequest {
  phone: string;
  nickname: string;
  name: string;
  gender: string;
  birthDate: string;
  address: string;
  teachingExperience: string;
  description: string;
  grade: number;
  subjectNames: string[];
}
export interface TeacherItem {
  teacher: Teacher;
  subjects: Subject[];
  avgRating: number;
}
export interface TeacherFilterParams {
  text?: string;
  selectedSubjects?: string[];
  ageMin?: number;
  ageMax?: number;
  selectedGender?: string;
  selectedGrade?: number;
}

export interface TeacherIdParam {
  teacherId: number
}
// TeacherService.ts

export interface ReservationRequest {
  teacherId: number;
  subjectName: string;
  startTime: string;
  duration: number;
}

export interface ReservationResponse {
  id: number;
  userId: string;
  username: string;
  teacherId: number;
  teacherName: string;
  subjectName: string;
  startTime: string;
  duration: number;
  state: 'PENDING' | 'CONFIRMED' | 'CANCELLED' | 'COMPLETED';
}
export class TeacherService {
  // 获取优秀教师
  static async getExcellentTeachers(): Promise<TeacherItem[]> {
    try {
      const result = await get<PageInfo<TeacherItem[]>>('/api/teacher/excellent', {
        "pageNum": 1,
        "pageSize": 3
      });
      return result ? result.data.list : [];
    } catch (error) {
      console.error('获取优秀教师失败:', error);
      return [];
    }
  }
  //根据id获取教师
  static async getTeacherById(id: number): Promise<TeacherItem|null> {
    try {
      const result = await get<TeacherItem>(`/api/teacher/${id}`);
      return result ? result.data : null;
    } catch (error) {
      console.error(`获取教师(ID=${id})详情失败:`, error);
      return null;
    }
  }
  static async getProfile(): Promise<TeacherItem|null> {
    try {
      const result = await get<TeacherItem>('/api/teacher/me');
      return result ? result.data : null;
    } catch (error) {
      console.error(`获取教师详情失败:`, error);
      return null;
    }
  }

  static async updateMyProfile(data: TeacherUpdateRequest): Promise<boolean> {
    try {
      const jsonBody = JSON.stringify(data);
      const res = await putRequest<null>('/api/teacher/me', jsonBody);
      return res?.code === 1;
    } catch (error) {
      console.error('更新教师信息失败:', error);
      return false;
    }
  }

  static async updateAvatar(fileUri: string): Promise<ApiResult<TeacherItem>|null> {
    try {
      const success = await postFile('/api/teacher/upload-avatar', fileUri);
      if (!success) return null;
      const result = await get<TeacherItem>('/api/teacher/me');
      return result ? result : null;
    } catch (error) {
      console.error(`获取用户详情失败:`, error);
      return null;
    }
  }

  // 获取筛选后的教师列表
  static async getFilteredTeachers(filters: TeacherFilterParams): Promise<TeacherItem[]> {
    try {
      const params: Record<string, string | number> = {
        'pageNum':1,
        'pageSize':20
      };
      if (filters.text !== undefined && filters.text !== null && filters.text != '') {
        params.text = filters.text;
      }
      if (filters.selectedSubjects && filters.selectedSubjects.length > 0) {
        params.subjectNames = filters.selectedSubjects.join(',');
      }

      if (filters.ageMin !== undefined && filters.ageMin !== 18) {
        params.minAge = filters.ageMin;
      }
      if (filters.ageMax !== undefined && filters.ageMax !== 70) {
        params.maxAge = filters.ageMax;
      }

      if (filters.selectedGender && filters.selectedGender !== 'all') {
        params.gender = filters.selectedGender.toUpperCase();
      }

      if (filters.selectedGrade !== undefined && filters.selectedGrade > 0) {
        params.grade = filters.selectedGrade;
      }

      const result = await get<PageInfo<TeacherItem[]>>(
        '/api/teacher/filter',
        params
      );

      return result?.data?.list ?? [];
    } catch (error) {
      console.error('获取筛选教师失败:', error);
      return [];
    }
  }

  // static createReservation(request: ReservationRequest): Promise<ReservationResponse | null> {
  //   postRequest<ReservationResponse>('/api/reservation', request)
  //     .then((result) => {
  //       if (result && result.code === 1) {
  //         return result.data;
  //       } else {
  //         console.error('预约失败:', result?.message || '未知错误');
  //         return null;
  //       }
  //     })
  //     .catch((error) => {
  //       console.error('网络异常:', error);
  //       return null;
  //     });
  // }


}

