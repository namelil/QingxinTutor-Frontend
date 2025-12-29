import http from '@ohos.net.http';
import { getAppContext } from 'ets/entryability/EntryAbility';
import { JSON } from '@kit.ArkTS';
import { getToken } from './StorageUtil';
import { common } from '@kit.AbilityKit';
import { cryptoFramework } from '@kit.CryptoArchitectureKit';

import fs from '@ohos.file.fs';
import { BusinessError, request } from '@kit.BasicServicesKit';

export const BASE_HOST = '192.168.43.239:8000';
export const BASE_URL = 'http://' + BASE_HOST;

export interface ApiResult<T> {
  code: number,
  message: string,
  data: T
}

// post method
export async function postFile(endpoint: string, fileUrl: string): Promise<boolean> {
  let context = getAppContext() as common.UIAbilityContext;
  let cacheDir = context.cacheDir;

  const parts = fileUrl.split('/');
  const originalFileName = parts[parts.length - 1] || 'avatar';
  const lowerName = originalFileName.toLowerCase();
  const sfxParts = lowerName.split('.');
  const fileSuffix = sfxParts[sfxParts.length - 1] || 'png';
  let contentType = 'image/png'; // 默认类型
  if (lowerName.endsWith('.jpg') || lowerName.endsWith('.jpeg')) {
    contentType = 'image/jpeg';
  } else if (lowerName.endsWith('.png')) {
    contentType = 'image/png';
  }

  const fileName = 'avatar_temp_' + Date.now() + lowerName;
  const tempPath = `${cacheDir}/${fileName}`;
  let srcFd: fs.File | null = null;
  let destFd: fs.File | null = null;
  try {
    srcFd = fs.openSync(fileUrl, fs.OpenMode.READ_ONLY);
    if (srcFd.fd < 0) {
      console.error('Failed to open source URI:', fileUrl);
      return false;
    }
    destFd = fs.openSync(tempPath, fs.OpenMode.CREATE | fs.OpenMode.WRITE_ONLY | fs.OpenMode.TRUNC);
    if (destFd.fd < 0) {
      console.error('Failed to create destination file:', tempPath);
      return false;
    }
    const bufferSize = 8192; // 8KB
    const buf = new ArrayBuffer(bufferSize);
    while (true) {
      const bytesRead = fs.readSync(srcFd.fd, buf);
      if (bytesRead <= 0) break; // 读完

      const writeBuf = buf.slice(0, bytesRead);
      const bytesWritten = fs.writeSync(destFd.fd, writeBuf);
      if (bytesWritten !== bytesRead) {
        throw new Error('Write incomplete');
      }
    }
  } catch (err) {
    console.error('Error during file copy:', err);
    return false;
  } finally {
    if (srcFd !== null && srcFd.fd >= 0) {
      fs.closeSync(srcFd);
    }
    if (destFd !== null && destFd.fd >= 0) {
      fs.closeSync(destFd);
    }
  }

  const token = await getToken(context);
  const hasValidToken = token?.trim() !== '';
  const headers: Record<string, string> = {
  };
  if (hasValidToken) {
    headers['Authorization'] = `Bearer ${token}`;
  }


  let attachments: Array<request.agent.FormItem> = [{
    name: "file",
    value: [
      {
        filename: lowerName,
        contentType: contentType,
        path: tempPath
      },
    ]
  }];
  let config: request.agent.Config = {
    action: request.agent.Action.UPLOAD,
    url: BASE_URL + endpoint,
    mode: request.agent.Mode.FOREGROUND,
    overwrite: true,
    method: "POST",
    headers: headers,
    data: attachments
  };
  return new Promise((resolve) => {
    request.agent.create(context, config)
      .then((task: request.agent.Task) => {
        // 启动任务
        task.start((err: BusinessError) => {
          if (err) {
            console.error(`Upload start failed: ${err.code} - ${err.message}`);
            request.agent.remove(task.tid); // 清理
            resolve(false);
            return;
          }
        });

        // 监听完成
        task.on('completed', () => {
          console.log('Upload completed successfully');
          request.agent.remove(task.tid);
          resolve(true);
        });

        // 监听失败
        task.on('failed', (progress)  => {
          request.agent.remove(task.tid);
          resolve(false);
        });

        // 可选：监听进度（不影响 resolve）
        task.on('progress', (progress) => {
        });
      })
      .catch((err: BusinessError) => {
        console.error(`Failed to create upload task: ${err.code} - ${err.message}`);
        resolve(false);
      });
  });
}

export async function postRequest<T>(
  endpoint: string ,json?: string): Promise<ApiResult<T>|null> {
  return apiRequest<T>(http.RequestMethod.POST, endpoint, json);
}
export async function putRequest<T>(
  endpoint: string ,json?: string): Promise<ApiResult<T>|null> {
  return apiRequest<T>(http.RequestMethod.PUT, endpoint, json);
}
export async function deleteRequest<T>(
  endpoint: string ,json?: string): Promise<ApiResult<T>|null> {
  return apiRequest<T>(http.RequestMethod.DELETE, endpoint, json);
}

async function apiRequest<T>(
  method: http.RequestMethod, endpoint: string ,json?: string): Promise<ApiResult<T>|null> {
  const httpRequest = http.createHttp();
  const url = BASE_URL + endpoint;

  try {
    const context = getAppContext();
    const token = await getToken(context);
    const hasValidToken = token?.trim() !== '';

    const headers: Record<string, string> = {
      'Content-Type': 'application/json'
    };

    if (hasValidToken) {
      headers['Authorization'] = `Bearer ${token}`;
    }

    const response = await httpRequest.request(url, {
      method: method,
      header: headers,
      extraData: json
    });

    // 解析响应体
    const result = JSON.parse(response.result as string) as ApiResult<T>;
    return result;
  } catch (err) {
    console.error(`[POST] Network or Parse Error on ${endpoint}:`, JSON.stringify(err));
    return null;
  } finally {
    httpRequest.destroy();
  }
}

export async function antiReplayPost<T>(
  endpoint: string ,json?: string): Promise<ApiResult<T>|null> {
  const httpRequest = http.createHttp();
  const url = BASE_URL + endpoint;

  try {
    const context = getAppContext();
    const token = await getToken(context);
    const hasValidToken = token?.trim() !== '';


      const random = cryptoFramework.createRandom();
      const byteLength = 16;
      const randomData = random.generateRandomSync(byteLength);
      // 转为十六进制字符串
      let hex = '';
      for (let i = 0; i < randomData.data.length; i++) {
        const byte = randomData.data[i];
        hex += byte.toString(16).padStart(2, '0');
      }


    const headers: Record<string, string> = {
      'Content-Type': 'application/json',
      'X-Timestamp': Date.now().toString(),
      'X-Nonce': hex.substring(0, 32)
    };

    if (hasValidToken) {
      headers['Authorization'] = `Bearer ${token}`;
    }

    const response = await httpRequest.request(url, {
      method: http.RequestMethod.POST,
      header: headers,
      extraData: json
    });

    // 解析响应体
    const result = JSON.parse(response.result as string) as ApiResult<T>;
    return result;
  } catch (err) {
    console.error(`[POST] Network or Parse Error on ${endpoint}:`, JSON.stringify(err));
    return null;
  } finally {
    httpRequest.destroy();
  }
}

function buildQueryString(params?: Record<string, string | number | boolean | (string | number)[]>): string {
  if (!params || Object.keys(params).length === 0) {
    return '';
  }

  const queryParts: string[] = [];
  const entries: [string, string | number | boolean | (string | number)[]][] = Object.entries(params);

  for (let i = 0; i < entries.length; i++) {
    const key = entries[i][0];
    const value = entries[i][1];

    if (value !== undefined && value !== null) {
      const serializedValue = Array.isArray(value)
        ? value.join(',')
        : String(value);
      queryParts.push(`${encodeURIComponent(key)}=${encodeURIComponent(serializedValue)}`);
    }
  }
  // console.error('QP: ' + queryParts);
  return queryParts.length > 0 ? '?' + queryParts.join('&') : '';
}


export async function get<T>(
  endpoint: string,
  params?: Record<string, string | number | boolean | (string | number)[]>
): Promise<ApiResult<T> | null> {
  const url = BASE_URL + endpoint + buildQueryString(params);
  const httpRequest = http.createHttp();

  try {
    const context = getAppContext();
    const token = await getToken(context);
    const hasValidToken = token?.trim() !== '';

    const headers: Record<string, string> = {
      'Content-Type': 'application/json'
    };

    if (hasValidToken) {
      headers['Authorization'] = `Bearer ${token}`;
    }

    const response = await httpRequest.request(url, {
      method: http.RequestMethod.GET,
      header: headers,
      expectDataType: http.HttpDataType.STRING
    });

    // 解析响应体
    const result = JSON.parse(response.result as string) as ApiResult<T>;
    return result;
  } catch (err) {
    console.error(`[GET] Network or Parse Error on ${endpoint}:`, JSON.stringify(err));
    return null;
  } finally {
    httpRequest.destroy();
  }
}