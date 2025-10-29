import {
  AlertItem,
  DeviceSummary,
  FeedingPlanSummary,
  FeedingTask,
  MedicalRecord,
  MetricPoint,
  NotificationPreference,
  PetProfile,
  TokenPair,
  DashboardStats,
} from '../common/api/ApiTypes';

/**
 * 应用全局状态模型
 */
@Observed
export class AppState {
  // 认证状态
  tokens?: TokenPair = undefined;
  username: string = '';
  apiBaseUrl: string = '';
  
  // UI 状态
  isLoading: boolean = false;
  isRefreshing: boolean = false;
  statusMessage: string = '';
  activeView: number = 0;
  topInset: number = 0;
  
  // 业务数据
  devices: DeviceSummary[] = [];
  plans: FeedingPlanSummary[] = [];
  alerts: AlertItem[] = [];
  pets: PetProfile[] = [];
  preferences: NotificationPreference[] = [];
  medicalRecords: MedicalRecord[] = [];

  // 仪表盘摘要
  householdName: string = '';
  lastSync: string = '';
  dashboardStats?: DashboardStats = undefined;
  
  // 健康数据
  weightMetrics: MetricPoint[] = [];
  intakeMetrics: MetricPoint[] = [];
  activityMetrics: MetricPoint[] = [];
  
  // 操作状态
  feedingDeviceId: number = -1;
  simulatingPlanId: number = -1;
  selectedPetId: number = -1;
  simulatedSlots: string[] = [];
  
  constructor() {}
  
  /**
   * 重置所有状态
   */
  reset(): void {
    this.tokens = undefined;
    this.username = '';
    this.isLoading = false;
    this.isRefreshing = false;
    this.statusMessage = '';
    this.activeView = 0;
    this.devices = [];
    this.plans = [];
    this.alerts = [];
    this.pets = [];
    this.preferences = [];
    this.medicalRecords = [];

    this.householdName = '';
    this.lastSync = '';
    this.dashboardStats = undefined;
    this.weightMetrics = [];
    this.intakeMetrics = [];
    this.activityMetrics = [];
    this.feedingDeviceId = -1;
    this.simulatingPlanId = -1;
    this.selectedPetId = -1;
    this.simulatedSlots = [];
  }
  
  /**
   * 检查是否已登录
   */
  isAuthenticated(): boolean {
    return this.tokens !== undefined && this.tokens !== null;
  }
  
  /**
   * 获取在线设备数量
   */
  getOnlineDeviceCount(): number {
    return this.devices.filter(device => 
      device.status && device.status.toLowerCase() === 'online'
    ).length;
  }
  
  /**
   * 获取启用的计划数量
   */
  getEnabledPlanCount(): number {
    return this.plans.filter(plan => plan.enabled).length;
  }
}

/**
 * 计划任务分组
 */
export interface PlanTaskGroup {
  planId: number;
  tasks: FeedingTask[];
}

/**
 * 色调样式
 */
export interface ToneStyle {
  text: string;
  background: string;
}

/**
 * 导航元数据
 */
export interface NavigationMeta {
  title: string;
  subtitle: string;
}

/**
 * 视图常量接口
 */
export interface ViewConstants {
  DASHBOARD: number;
  FEEDING: number;
  HEALTH: number;
  PETS: number;
  NOTIFICATIONS: number;
  SETTINGS: number;
}

/**
 * 偏好设置键接口
 */
export interface PreferenceKeys {
  ACCESS_TOKEN: string;
  REFRESH_TOKEN: string;
  USERNAME: string;
  BASE_URL: string;
  EXPIRES_IN: string;
  PASSWORD: string;
  REMEMBER_PASSWORD: string;
}

/**
 * 偏好设置常量接口
 */
export interface PreferenceConstants {
  FILE: string;
  KEYS: PreferenceKeys;
}

/**
 * 视图常量
 */
export const VIEW_CONSTANTS: ViewConstants = {
  DASHBOARD: 0,
  FEEDING: 1,
  HEALTH: 2,
  PETS: 3,
  NOTIFICATIONS: 4,
  SETTINGS: 5
};

/**
 * 偏好设置常量
 */
export const PREFERENCE_CONSTANTS: PreferenceConstants = {
  FILE: 'petcare_prefs',
  KEYS: {
    ACCESS_TOKEN: 'accessToken',
    REFRESH_TOKEN: 'refreshToken',
    USERNAME: 'username',
    BASE_URL: 'baseUrl',
    EXPIRES_IN: 'expiresIn',
    PASSWORD: 'savedPassword',
    REMEMBER_PASSWORD: 'rememberPassword'
  }
};