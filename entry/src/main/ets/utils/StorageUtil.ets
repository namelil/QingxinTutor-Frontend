// utils/StorageUtil.ets
import preferences from '@ohos.data.preferences';
import type { Context } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

const PREFS_NAME = 'user_auth_prefs';

// 保存账号（用于回显）
export async function saveUsername(context: Context, username: string): Promise<void> {
  const prefs = await preferences.getPreferences(context, PREFS_NAME);
  await prefs.put('username', username);
  await prefs.flush();
}

// 保存 Token
export async function saveToken(context: Context, token: string): Promise<void> {
  const prefs = await preferences.getPreferences(context, PREFS_NAME);
  await prefs.put('auth_token', token);
  await prefs.flush();
}

// 保存“记住我”状态
export async function setRememberMe(context: Context, enabled: boolean): Promise<void> {
  const prefs = await preferences.getPreferences(context, PREFS_NAME);
  await prefs.put('remember_me', enabled);
  await prefs.flush();
}

const DOMAIN = 0x1234;

export async function getUsername(context: Context): Promise<string> {
  try {
    const prefs = await preferences.getPreferences(context, PREFS_NAME);
    const value = await prefs.get('username', '');

    // 可选：记录读取结果（开发阶段）
    hilog.info(DOMAIN, 'StorageUtil', 'Read username: %{public}s', value || '<empty>');

    return typeof value === 'string' ? value : '';
  } catch (error) {
    hilog.error(DOMAIN, 'StorageUtil', 'Failed to get username: %{public}s', JSON.stringify(error));
    return '';
  }
}

export async function getToken(context: Context): Promise<string> {
  const prefs = await preferences.getPreferences(context, PREFS_NAME);
  const value = await prefs.get('auth_token', '');
  return value as string;
}
// utils/StorageUtil.ets
export async function savePassword(context: Context, password: string): Promise<void> {
  const prefs = await preferences.getPreferences(context, PREFS_NAME);
  await prefs.put('password', password);
  await prefs.flush();
}

export async function getPassword(context: Context): Promise<string> {
  const prefs = await preferences.getPreferences(context, PREFS_NAME);
  const value = await prefs.get('password', '');
  return value as string;
}
// 是否启用自动登录
export async function isRememberMeEnabled(context: Context): Promise<boolean> {
  const prefs = await preferences.getPreferences(context, PREFS_NAME);
  const value = await prefs.get('remember_me', false);
  return value as boolean;
}

// 清除登录状态（退出登录时调用）
export async function clearAuthData(context: Context): Promise<void> {
  const prefs = await preferences.getPreferences(context, PREFS_NAME);
  await prefs.delete('auth_token');
  await prefs.delete('remember_me');
  await prefs.delete('role');
  await prefs.flush();
}

export async function getRole(context: Context): Promise<string> {
  const prefs = await preferences.getPreferences(context, PREFS_NAME);
  const value = await prefs.get('role', '');
  return value as string;
}

export async function saveRole(context: Context, role: string) : Promise<void> {
  const prefs = await preferences.getPreferences(context, PREFS_NAME);
  await prefs.put('role', role);
  await prefs.flush();
}