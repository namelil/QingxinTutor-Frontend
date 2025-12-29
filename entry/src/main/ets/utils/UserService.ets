import { ApiResult, get, postFile, putRequest } from "ets/utils/api";

export interface UserResult {
  id: string;
  username: string;
  nickname:string|null;
  icon: string|null;
  address: string|null;
  role: string;
  auth:UserAuthResult;
}

export interface UserAuthResult {
  hasPassword: boolean,
  email: string|null,
  githubId: string|null
}

export class UserService {
  //根据id获取教师
  static async getUserById(id: string): Promise<UserResult | null> {
    try {
      const result = await get<UserResult>(`/api/user/${id}`);
      return result ? result.data : null;
    } catch (error) {
      console.error(`获取用户(ID=${id})详情失败:`, error);
      return null;
    }
  }
  static async getAllUser(): Promise<UserResult[]> {
    try {
      const result = await get<UserResult[]>('/api/user/all');
      return result ? result.data : [];
    } catch (error) {
      console.error(`获取用户详情失败:`, error);
      return [];
    }
  }
  static async getUser(): Promise<UserResult | null> {
    try {
      const result = await get<UserResult>('/api/user/me');
      return result ? result.data : null;
    } catch (error) {
      console.error(`获取用户详情失败:`, error);
      return null;
    }
  }

  static async updateInfo(username: string, nickname: string | null, address: string | null): Promise<ApiResult<UserResult>|null> {
    try {
      const result = await putRequest<UserResult>('/api/user/me', JSON.stringify({
        username: username,
        nickname: nickname,
        address: address
      }));
      return result ? result : null;
    } catch (error) {
      console.error(`更新用户详情失败:`, error);
      return null;
    }
  }

  static async updateAvatar(fileUri: string): Promise<ApiResult<UserResult>|null> {
    try {
      const success = await postFile('/api/user/upload-avatar', fileUri);
      if (!success) return null;
      const result = await get<UserResult>('/api/user/me');
      return result ? result : null;
    } catch (error) {
      console.error(`获取用户详情失败:`, error);
      return null;
    }
  }
}