import { antiReplayPost, ApiResult, get, postRequest } from "ets/utils/api";

// 钱包信息
export interface WalletInfo {
  balance: number;   // 余额
  points: number;    // 积分
}
export interface Voucher {
  id: number;
  amount: number;
  expireTime: string;
}
// 充值记录
export interface RechargeRecord {
  id: number;
  outTradeNo: string;
  amount: number;
  state: 'PENDING' | 'SUCCESS' | 'FAILED';
  createTime: string;
  completeTime: string | null;
}
// 充值请求成功后返回的支付信息
export interface RechargeResponse {
  state: 'PENDING' | 'SUCCESS' | 'FAILED';
  payUrl: string;
}

// 在 UserService 类中添加方法
export class WalletService {
  static async getWallet(): Promise<ApiResult<WalletInfo> | null> {
    return await get<WalletInfo>('/api/wallet');
  }

  static async getRechargeRecords(): Promise<ApiResult<RechargeRecord[]> | null> {
    return await get<RechargeRecord[]>('/api/wallet/recharges');
  }

  static async getVouchers(): Promise<ApiResult<Voucher[]> | null> {
    return await get<Voucher[]>('/api/voucher/all');
  }

  static async recharge(amount: number): Promise<ApiResult<RechargeResponse> | null> {
    if (amount <= 0) {
      return null;
    }
    const body = JSON.stringify({ amount });
    return await antiReplayPost<RechargeResponse>('/api/wallet/recharge', body);
  }

}