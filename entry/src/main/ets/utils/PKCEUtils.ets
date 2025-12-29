// PKCEUtils.ets
import cryptoFramework from '@ohos.security.cryptoFramework';
import util from '@ohos.util';

export interface PKCEPair {
  codeVerifier: string;
  codeChallenge: string;
}

export class PKCEUtils {
  private static TAG: string = 'PKCEUtils';

  /**
   * 生成code_verifier (RFC 7636标准)
   * 长度：43-128字符，字符集：A-Za-z0-9-._~
   */
  public static async generateCodeVerifier(): Promise<string> {
    try {
      // 生成32字节的随机数据（256位）
      const randomArray = new Uint8Array(32);
      for (let i = 0; i < randomArray.length; i++) {
        randomArray[i] = Math.floor(Math.random() * 256);
      }

      // 转换为Base64 URL安全格式
      return PKCEUtils.arrayToBase64Url(randomArray);
    } catch (error) {
      console.error(`${PKCEUtils.TAG} generateCodeVerifier error: ${JSON.stringify(error)}`);
      return "";
    }
  }

  /**
   * 生成code_challenge (使用S256方法)
   * @param codeVerifier code_verifier字符串
   * @returns code_challenge字符串
   */
  public static async generateCodeChallenge(codeVerifier: string): Promise<string> {
    try {
      // 验证输入
      if (!codeVerifier || codeVerifier.length < 43 || codeVerifier.length > 128) {
        throw new Error('Invalid code_verifier length');
      }

      // 对code_verifier进行SHA256哈希
      const hash = await PKCEUtils.sha256(codeVerifier);

      // 转换为Base64 URL安全格式
      return PKCEUtils.arrayToBase64Url(hash);
    } catch (error) {
      console.error(`${PKCEUtils.TAG} generateCodeChallenge error: ${JSON.stringify(error)}`);
      return "";
    }
  }

  /**
   * 生成完整的PKCE参数对
   */
  public static async generatePKCE(): Promise<PKCEPair> {
    const codeVerifier = await PKCEUtils.generateCodeVerifier();
    const codeChallenge = await PKCEUtils.generateCodeChallenge(codeVerifier);

    return {
      codeVerifier,
      codeChallenge
    };
  }

  /**
   * SHA256哈希计算
   * @param message 输入字符串
   * @returns Uint8Array哈希结果
   */
  private static async sha256(message: string): Promise<Uint8Array> {
    return new Promise((resolve, reject) => {
      try {
        // 创建SHA256实例
        const sha256 = cryptoFramework.createMd('SHA256');

        // 将字符串转换为Uint8Array
        const encoder = new util.TextEncoder();
        const messageArray = encoder.encodeInto(message);

        const dataBlob: cryptoFramework.DataBlob = {
          data: messageArray
        };

        // 更新哈希数据
        sha256.update(dataBlob);

        // 计算哈希
        sha256.digest((err, hashData) => {
          if (err) {
            reject(err);
            return;
          }

          // 将结果转换为Uint8Array
          const hashArray = new Uint8Array(hashData.data);
          resolve(hashArray);
        });
      } catch (error) {
        reject(error);
      }
    });
  }

  /**
   * 将Uint8Array转换为Base64 URL安全格式
   */
  private static arrayToBase64Url(array: Uint8Array): string {
    try {
      // 使用util.base64进行Base64编码
      const base64 :string = new util.Base64Helper().encodeToStringSync(array);

      // 转换为URL安全格式
      return base64
        .replace(/\+/g, '-')
        .replace(/\//g, '_')
        .replace(/=/g, '');
    } catch (error) {
      console.error(`${PKCEUtils.TAG} arrayToBase64Url error: ${JSON.stringify(error)}`);
      return "";
    }
  }

  /**
   * 验证code_verifier的有效性
   */
  public static isValidCodeVerifier(codeVerifier: string): boolean {
    if (!codeVerifier) return false;

    // 检查长度
    if (codeVerifier.length < 43 || codeVerifier.length > 128) {
      return false;
    }

    // 检查字符集：A-Za-z0-9-._~
    const validChars = /^[A-Za-z0-9\-._~]+$/;
    return validChars.test(codeVerifier);
  }
}