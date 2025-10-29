import { ApiClient } from '../common/api/ApiClient';
import { TokenPair } from '../common/api/ApiTypes';
import { AppState, PREFERENCE_CONSTANTS, VIEW_CONSTANTS } from '../models/AppState';
import { GlobalContext } from '../common/utils/GlobalContext';
import preferences from '@ohos.data.preferences';

// 显式声明登录信息接口，避免 ArkTS 对对象字面量类型的限制
interface SavedLoginInfo {
  username: string;
  password: string;
  rememberPassword: boolean;
  baseUrl: string;
}

/**
 * 主视图模型 - 管理应用的核心业务逻辑和状态
 */
export class MainViewModel {
  private api: ApiClient = ApiClient.getInstance();
  private preferenceStore?: preferences.Preferences;
  private hasRestoredSession: boolean = false;
  
  // 应用状态
  public appState: AppState = new AppState();
  
  // 导航项目
  public readonly navItems: number[] = [
    VIEW_CONSTANTS.DASHBOARD,
    VIEW_CONSTANTS.FEEDING,
    VIEW_CONSTANTS.PETS, // 合并后的“宠物与健康”
    VIEW_CONSTANTS.NOTIFICATIONS,
    VIEW_CONSTANTS.SETTINGS
  ];
  
  constructor() {
    this.appState.apiBaseUrl = this.api.getBaseUrl();
  }
  
  /**
   * 初始化视图模型
   */
  async initialize(): Promise<void> {
    try {
      // 设置顶部安全区域
      const inset: number = GlobalContext.getAvoidInset();
      this.appState.topInset = inset;
      
      // 恢复会话
      if (!this.hasRestoredSession) {
        await this.restoreSession();
        this.hasRestoredSession = true;
      }
    } catch (error) {
      console.error('初始化失败:', error);
      this.appState.statusMessage = '初始化失败，请重试';
    }
  }
  
  /**
   * 处理登录
   */
  async handleLogin(username: string, password: string, baseUrl: string, rememberPassword: boolean = false): Promise<boolean> {
    if (this.appState.isLoading) {
      return false;
    }
    
    this.appState.isLoading = true;
    this.appState.statusMessage = '';
    
    try {
      // 更新API基础URL
      if (baseUrl !== this.api.getBaseUrl()) {
        this.api.setBaseUrl(baseUrl);
        this.appState.apiBaseUrl = baseUrl;
        await this.persistBaseUrl();
      }

      // 先保存记住密码标记与用户名（不保存密码），确保即使登录失败也能预填用户名
      await this.persistLoginPrefs(username, '', rememberPassword);
      
      // 执行登录
      const tokens: TokenPair = await this.api.login(username, password);
      
      // 保存认证信息
      this.appState.tokens = tokens;
      this.appState.username = username;
      
      // 持久化会话
      await this.persistSession(tokens, username);
      
      // 登录成功后再保存密码（仅在记住密码开启时）
      await this.persistLoginPrefs(username, password, rememberPassword);

      // 加载数据（先请求到服务端数据）
      await this.loadAllData();

      // 请求到数据后再切回仪表盘，依靠状态变更触发 UI 更新
      this.switchView(VIEW_CONSTANTS.DASHBOARD);
      // 不再调用 handleRefresh，避免重复请求数据
      this.appState.statusMessage = '登录成功，仪表盘已更新';
      
      this.appState.statusMessage = '登录成功';
      return true;
      
    } catch (error) {
      console.error('登录失败:', error);
      this.appState.statusMessage = `登录失败: ${error}`;
      return false;
    } finally {
      this.appState.isLoading = false;
    }
  }

  /**
   * 持久化登录偏好（用户名已在会话中保存，密码与记住标记在此保存）
   */
  private async persistLoginPrefs(username: string, password: string, remember: boolean): Promise<void> {
    try {
      const store = await this.getPreferenceStore();
      if (!store) return;
      await store.put(PREFERENCE_CONSTANTS.KEYS.REMEMBER_PASSWORD, remember);
      // 始终写入用户名以便登录页预填（即使登录失败）
      await store.put(PREFERENCE_CONSTANTS.KEYS.USERNAME, username);
      // 仅在记住密码开启且提供了非空密码时保存密码
      if (remember && password && password.length > 0) {
        await store.put(PREFERENCE_CONSTANTS.KEYS.PASSWORD, password);
      } else if (!remember) {
        await store.delete(PREFERENCE_CONSTANTS.KEYS.PASSWORD);
      }
      await store.flush();
    } catch (error) {
      console.error('保存登录偏好失败:', error);
    }
  }

  /**
   * 读取已保存的登录信息用于登录页预填
   */
  public async getSavedLogin(): Promise<SavedLoginInfo> {
    const result: SavedLoginInfo = { username: '', password: '', rememberPassword: false, baseUrl: '' };
    try {
      const store = await this.getPreferenceStore();
      if (!store) return result;
      const usernameValue = await store.get(PREFERENCE_CONSTANTS.KEYS.USERNAME, '');
      const passwordValue = await store.get(PREFERENCE_CONSTANTS.KEYS.PASSWORD, '');
      const rememberValue = await store.get(PREFERENCE_CONSTANTS.KEYS.REMEMBER_PASSWORD, false);
      const baseUrlValue = await store.get(PREFERENCE_CONSTANTS.KEYS.BASE_URL, '');
      result.username = (usernameValue as string) || '';
      result.password = (passwordValue as string) || '';
      result.rememberPassword = Boolean(rememberValue);
      result.baseUrl = (baseUrlValue as string) || '';
    } catch (error) {
      console.error('读取登录偏好失败:', error);
    }
    return result;
  }
  
  /**
   * 处理刷新
   */
  async handleRefresh(): Promise<void> {
    if (!this.appState.isAuthenticated() || this.appState.isRefreshing) {
      return;
    }
    
    this.appState.isRefreshing = true;
    this.appState.statusMessage = '';
    
    try {
      await this.loadAllData();
      this.appState.statusMessage = '数据已更新';
    } catch (error) {
      console.error('刷新失败:', error);
      this.appState.statusMessage = `刷新失败: ${error}`;
    } finally {
      this.appState.isRefreshing = false;
    }
  }
  
  /**
   * 切换视图
   */
  switchView(viewId: number): void {
    if (this.appState.activeView !== viewId) {
      this.appState.activeView = viewId;
      this.appState.statusMessage = '';
    }
  }
  
  /**
   * 投喂设备
   */
  async feedDevice(deviceId: number): Promise<boolean> {
    if (this.appState.feedingDeviceId === deviceId) {
      return false;
    }
    
    this.appState.feedingDeviceId = deviceId;
    this.appState.statusMessage = '';
    
    try {
      await this.api.sendFeedCommand(deviceId, 20);
      this.appState.statusMessage = '投喂指令已发送';
      
      // 刷新设备状态
      await this.loadDevices();
      return true;
      
    } catch (error) {
      console.error('投喂失败:', error);
      this.appState.statusMessage = `投喂失败: ${error}`;
      return false;
    } finally {
      this.appState.feedingDeviceId = -1;
    }
  }
  
  /**
   * 模拟计划
   */
  async simulatePlan(planId: number): Promise<boolean> {
    if (this.appState.simulatingPlanId === planId) {
      return false;
    }
    
    this.appState.simulatingPlanId = planId;
    this.appState.statusMessage = '';
    
    try {
      const slots = await this.api.simulatePlan(planId);
      this.appState.simulatedSlots = slots;
      this.appState.statusMessage = '执行完成';
      return true;
      
    } catch (error) {
      console.error('执行失败:', error);
      this.appState.statusMessage = `执行失败: ${error}`;
      return false;
    } finally {
      this.appState.simulatingPlanId = -1;
    }
  }
  
  /**
   * 选择宠物
   */
  async selectPet(petId: number): Promise<void> {
    if (this.appState.selectedPetId === petId) {
      return;
    }
    
    this.appState.selectedPetId = petId;
    this.appState.statusMessage = '';
    
    try {
      // 加载宠物相关数据
      await Promise.all([
        this.loadMedicalRecords(petId),
        this.loadHealthMetrics(petId)
      ]);
    } catch (error) {
      console.error('加载宠物数据失败:', error);
      this.appState.statusMessage = `加载宠物数据失败: ${error}`;
    }
  }
  
  /**
   * 登出
   */
  async logout(): Promise<void> {
    try {
      // 清除会话存储
      await this.clearSessionStorage();
      
      // 重置状态
      this.appState.reset();
      this.hasRestoredSession = false;
      
      this.appState.statusMessage = '已退出登录';
    } catch (error) {
      console.error('登出失败:', error);
      this.appState.statusMessage = `登出失败: ${error}`;
    }
  }
  
  /**
   * 加载所有数据
   */
  private async loadAllData(): Promise<void> {
    if (!this.appState.isAuthenticated()) {
      return;
    }
    
    try {
      await Promise.all([
        this.loadDevices(),
        this.loadPlans(),
        this.loadAlerts(),
        this.loadPets(),
        this.loadPreferences(),
        this.loadDashboardSummary()
      ]);
    } catch (error) {
      console.error('加载数据失败:', error);
      throw new Error('加载数据失败: ' + (error instanceof Error ? error.message : String(error)));
    }
  }
  
  /**
   * 加载设备数据
   */
  private async loadDevices(): Promise<void> {
    try {
      const devices = await this.api.fetchDevices();
      this.appState.devices = devices;
    } catch (error) {
      console.error('加载设备失败:', error);
    }
  }

  /**
   * 加载计划数据
   */
  private async loadPlans(): Promise<void> {
    try {
      const plans = await this.api.fetchFeedingPlans();
      this.appState.plans = plans;
    } catch (error) {
      console.error('加载计划失败:', error);
    }
  }

  /**
   * 加载警报数据
   */
  private async loadAlerts(): Promise<void> {
    try {
      const alerts = await this.api.fetchAlerts();
      this.appState.alerts = alerts;
    } catch (error) {
      console.error('加载警报失败:', error);
    }
  }

  /**
   * 加载宠物数据
   */
  private async loadPets(): Promise<void> {
    try {
      const pets = await this.api.fetchPets();
      this.appState.pets = pets;
    } catch (error) {
      console.error('加载宠物失败:', error);
    }
  }

  /**
   * 加载偏好设置数据
   */
  private async loadPreferences(): Promise<void> {
    try {
      const preferences = await this.api.fetchNotificationPreferences();
      this.appState.preferences = preferences;
    } catch (error) {
      console.error('加载偏好设置失败:', error);
    }
  }

  /**
   * 加载医疗记录数据
   */
  private async loadMedicalRecords(petId: number): Promise<void> {
    try {
      const records = await this.api.fetchMedicalRecords(petId);
      this.appState.medicalRecords = records;
    } catch (error) {
      console.error('加载医疗记录失败:', error);
    }
  }

  /**
   * 加载健康指标数据
   */
  private async loadHealthMetrics(petId: number): Promise<void> {
    try {
      const weightMetrics = await this.api.fetchMetrics(petId, 'weight', '30d');
      const intakeMetrics = await this.api.fetchMetrics(petId, 'intake', '30d');
      const activityMetrics = await this.api.fetchMetrics(petId, 'activity', '30d');
      
      this.appState.weightMetrics = weightMetrics;
      this.appState.intakeMetrics = intakeMetrics;
      this.appState.activityMetrics = activityMetrics;
    } catch (error) {
      console.error('加载健康指标失败:', error);
    }
  }

  /**
   * 加载仪表盘摘要
   */
  private async loadDashboardSummary(): Promise<void> {
    try {
      const summary = await this.api.fetchDashboardSummary();
      this.appState.householdName = summary.householdName;
      this.appState.lastSync = summary.lastSync;
      this.appState.dashboardStats = summary.stats;
    } catch (error) {
      console.error('加载仪表盘摘要失败:', error);
    }
  }
  
  /**
   * 获取偏好设置存储
   */
  private async getPreferenceStore(): Promise<preferences.Preferences | undefined> {
    if (this.preferenceStore) {
      return this.preferenceStore;
    }
    
    try {
      const ctx = GlobalContext.getContext();
      if (!ctx) {
        console.error('获取偏好设置存储失败: 应用上下文未初始化');
        return undefined;
      }
      this.preferenceStore = await preferences.getPreferences(
        ctx,
        PREFERENCE_CONSTANTS.FILE
      );
      return this.preferenceStore;
    } catch (error) {
      console.error('获取偏好设置存储失败:', error);
      return undefined;
    }
  }
  
  /**
   * 持久化基础URL
   */
  private async persistBaseUrl(): Promise<void> {
    try {
      const store = await this.getPreferenceStore();
      if (store) {
        await store.put(PREFERENCE_CONSTANTS.KEYS.BASE_URL, this.appState.apiBaseUrl);
        await store.flush();
      }
    } catch (error) {
      console.error('保存基础URL失败:', error);
    }
  }
  
  /**
   * 持久化会话
   */
  private async persistSession(tokens: TokenPair, username: string): Promise<void> {
    try {
      const store = await this.getPreferenceStore();
      if (store) {
        await store.put(PREFERENCE_CONSTANTS.KEYS.ACCESS_TOKEN, tokens.accessToken);
        await store.put(PREFERENCE_CONSTANTS.KEYS.REFRESH_TOKEN, tokens.refreshToken);
        await store.put(PREFERENCE_CONSTANTS.KEYS.USERNAME, username);
        await store.put(PREFERENCE_CONSTANTS.KEYS.EXPIRES_IN, tokens.expiresIn);
        await store.flush();
      }
    } catch (error) {
      console.error('保存会话失败:', error);
    }
  }
  
  /**
   * 恢复会话
   */
  private async restoreSession(): Promise<void> {
    try {
      const store = await this.getPreferenceStore();
      if (!store) {
        return;
      }
      
      const accessTokenValue = await store.get(PREFERENCE_CONSTANTS.KEYS.ACCESS_TOKEN, '');
      const refreshTokenValue = await store.get(PREFERENCE_CONSTANTS.KEYS.REFRESH_TOKEN, '');
      const usernameValue = await store.get(PREFERENCE_CONSTANTS.KEYS.USERNAME, '');
      const baseUrlValue = await store.get(PREFERENCE_CONSTANTS.KEYS.BASE_URL, '');
      const expiresInValue = await store.get(PREFERENCE_CONSTANTS.KEYS.EXPIRES_IN, 0);
      
      if (accessTokenValue && refreshTokenValue && usernameValue) {
        this.appState.tokens = {
          accessToken: accessTokenValue as string,
          refreshToken: refreshTokenValue as string,
          expiresIn: expiresInValue as number
        };
        this.appState.username = usernameValue as string;
        this.appState.apiBaseUrl = baseUrlValue as string;
        this.api.setToken(accessTokenValue as string);
        
        // 恢复API配置
        if (baseUrlValue) {
          this.api.setBaseUrl(baseUrlValue as string);
          this.appState.apiBaseUrl = baseUrlValue as string;
        }
        
        // 设置API认证 - 已经在上面设置了token
        
        // 加载数据
        await this.loadAllData();
      }
    } catch (error) {
      console.error('恢复会话失败:', error);
      // 清除可能损坏的会话数据
      await this.clearSessionStorage();
    }
  }
  
  /**
   * 清除会话存储
   */
  private async clearSessionStorage(): Promise<void> {
    try {
      const store = await this.getPreferenceStore();
      if (store) {
        // 根据记住密码标记决定是否保留用户名
        const rememberValue = await store.get(PREFERENCE_CONSTANTS.KEYS.REMEMBER_PASSWORD, false);
        const remember = Boolean(rememberValue);
        await store.delete(PREFERENCE_CONSTANTS.KEYS.ACCESS_TOKEN);
        await store.delete(PREFERENCE_CONSTANTS.KEYS.REFRESH_TOKEN);
        if (!remember) {
          await store.delete(PREFERENCE_CONSTANTS.KEYS.USERNAME);
        }
        await store.delete(PREFERENCE_CONSTANTS.KEYS.EXPIRES_IN);
        await store.flush();
      }
    } catch (error) {
      console.error('清除会话存储失败:', error);
    }
  }
}