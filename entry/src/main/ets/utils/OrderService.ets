import { get, postRequest, putRequest } from 'ets/utils/api';
import { ApiResult } from 'ets/utils/api';

export type OrderState = 'PENDING' | 'PAID' | 'CANCELLED';

export interface Order {
  id: number;
  userId: string;
  username: string;
  reservationId: number;
  item: string;
  quantity: number;
  price: number;
  state: OrderState;
  createTime: string;
}


export class OrderService {

  static async getOrders(
    reservationId?: number,
    state?: OrderState
  ): Promise<Order[] | null> {
    const params: Record<string, string | number> = {};
    if(reservationId){
      params.reservationId = reservationId;
    }
    if (state) {
      params.state = state.toLowerCase();
    }

    const result = await get<Order[]>('/api/order', params);
    return result?.code === 1 ? result.data : null;
  }

  static async getOrderById(id: number): Promise<Order | null> {
    const result = await get<Order>(`/api/order/${id}`);
    return result?.code === 1 ? result.data : null;
  }

  static async createOrder(
    reservationId: number,
    item: string,
    quantity: number,
    price: number
  ): Promise<Order | null> {
    const body = JSON.stringify({ item, quantity, price });
    const result = await postRequest<Order>(
      `/api/order/reservation/${reservationId}`,
      body
    );
    return result?.code === 1 ? result.data : null;
  }

  static async payOrder(orderId: number, voucherIds: number[] = []): Promise<ApiResult<null> | null> {
    const body = JSON.stringify({ voucherIds: voucherIds });
    const result = await putRequest<null>(`/api/order/${orderId}/pay`, body);
    return result ? result:null;
  }

  static async cancelOrder(orderId: number): Promise<boolean> {
    const result = await putRequest<null>(`/api/order/${orderId}/cancel`);
    return result?.code === 1;
  }
}