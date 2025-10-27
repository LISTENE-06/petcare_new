import httpClient from '@ohos.net.http';
import {
  AlertItem,
  DashboardSummary,
  DeviceSummary,
  FeedingPlanSummary,
  FeedingSlot,
  FeedingTask,
  MedicalRecord,
  MetricPoint,
  NotificationPreference,
  PetProfile,
  TokenPair,
} from './ApiTypes';

interface ApiResponse<T> {
  data: T;
  success?: boolean;
  error?: string;
}

interface TokenResponseData {
  access_token: string;
  refresh_token: string;
  expires_in: number;
}

interface DeviceResponseItem {
  id: number;
  name: string;
  room?: string;
  status: string;
  last_seen?: string;
}

interface FeedingPlanResponseItem {
  id: number;
  pet_id: number;
  device_id: number;
  plan_name: string;
  grams: number;
  feed_type: string;
  enabled: boolean;
  timezone: string;
  slots?: FeedingSlotResponseItem[];
}

interface FeedingSlotResponseItem {
  time: string;
  grams?: number;
  type?: string;
  weekday?: number;
}

interface AlertResponseItem {
  id: number;
  alert_type: string;
  level: string;
  message: string;
  triggered_at: string;
  status: string;
}

interface PetResponseItem {
  id: number;
  name: string;
  species: string;
  breed?: string;
  avatar?: string;
}

interface NotificationPreferenceResponseItem {
  id: number;
  channel: string;
  quiet_hours?: string;
  enabled: boolean;
}

interface MetricResponseItem {
  metric: string;
  value: number;
  recorded_at: string;
}

interface FeedingTaskResponseItem {
  id: number;
  plan_id: number;
  scheduled_at: string;
  status: string;
  result?: string;
  command_id?: number;
  executed_at?: string;
  created_at: string;
  updated_at: string;
}

interface MedicalRecordResponseItem {
  id: number;
  record_type: string;
  title: string;
  description?: string;
  scheduled_at?: string;
  status: string;
  created_at: string;
  updated_at: string;
}

interface DashboardStatsResponseItem {
  online_devices: number;
  enabled_plans: number;
  today_fed_grams: number;
  next_feeding_time?: string;
}

interface DashboardSummaryResponseItem {
  household_name: string;
  last_sync: string;
  stats: DashboardStatsResponseItem;
}

interface LoginPayload {
  username: string;
  password: string;
}

interface RefreshTokenPayload {
  refresh_token: string;
}

interface NotificationPreferencePayload {
  channel: string;
  quiet_hours?: string;
  enabled: boolean;
}

interface FeedCommandPayload {
  grams: number;
}

interface FeedingPlanUpdatePayload {
  enabled: boolean;
}

interface QueryPair {
  key: string;
  value: string;
}

interface HttpHeader {
  'Content-Type': string;
  Authorization?: string;
}

const DEFAULT_BASE_URL: string = 'http://127.0.0.1:8000/api/v1';

export class ApiClient {
  private static instance?: ApiClient;
  private httpRequest: httpClient.HttpRequest;
  private baseUrl: string;
  private token: string = '';

  private constructor(baseUrl: string) {
    this.baseUrl = this.normalizeBaseUrl(baseUrl);
    this.httpRequest = httpClient.createHttp();
  }

  static getInstance(): ApiClient {
    if (!ApiClient.instance) {
      ApiClient.instance = new ApiClient(DEFAULT_BASE_URL);
    }
    return ApiClient.instance;
  }

  getBaseUrl(): string {
    return this.baseUrl;
  }

  setBaseUrl(url: string): void {
    const normalized = this.normalizeBaseUrl(url);
    if (normalized === this.baseUrl) {
      return;
    }
    this.baseUrl = normalized;
    this.httpRequest.destroy();
    this.httpRequest = httpClient.createHttp();
  }

  setToken(token: string): void {
    this.token = token;
  }

  clearToken(): void {
    this.token = '';
  }

  async login(username: string, password: string): Promise<TokenPair> {
    const payload: LoginPayload = { username: username, password: password };
    const response = await this.request<ApiResponse<TokenResponseData>>(
      httpClient.RequestMethod.POST,
      '/auth/login',
      payload,
    );
    const data = response.data;
    const tokens: TokenPair = {
      accessToken: data.access_token,
      refreshToken: data.refresh_token,
      expiresIn: data.expires_in,
    };
    this.setToken(tokens.accessToken);
    return tokens;
  }

  async refreshToken(refreshToken: string): Promise<TokenPair> {
    const payload: RefreshTokenPayload = { refresh_token: refreshToken };
    const response = await this.request<ApiResponse<TokenResponseData>>(
      httpClient.RequestMethod.POST,
      '/auth/refresh',
      payload,
    );
    const data = response.data;
    const tokens: TokenPair = {
      accessToken: data.access_token,
      refreshToken: data.refresh_token,
      expiresIn: data.expires_in,
    };
    this.setToken(tokens.accessToken);
    return tokens;
  }

  async logout(): Promise<void> {
    await this.request<ApiResponse<object>>(
      httpClient.RequestMethod.POST,
      '/auth/logout',
    );
    this.clearToken();
  }

  async fetchDevices(): Promise<DeviceSummary[]> {
    const response = await this.request<ApiResponse<DeviceResponseItem[]>>(httpClient.RequestMethod.GET, '/devices/');
    const result: DeviceSummary[] = [];
    const list = response.data;
    if (list) {
      for (let index = 0; index < list.length; index++) {
        const item = list[index];
        const mapped: DeviceSummary = {
          id: item.id,
          name: item.name,
          room: item.room,
          status: item.status,
          lastSeen: item.last_seen,
        };
        result.push(mapped);
      }
    }
    return result;
  }

  async fetchFeedingPlans(): Promise<FeedingPlanSummary[]> {
    const response = await this.request<ApiResponse<FeedingPlanResponseItem[]>>(httpClient.RequestMethod.GET, '/feeding-plans/');
    const result: FeedingPlanSummary[] = [];
    const list = response.data;
    if (list) {
      for (let index = 0; index < list.length; index++) {
        const item = list[index];
        const plan: FeedingPlanSummary = {
          id: item.id,
          petId: item.pet_id,
          deviceId: item.device_id,
          planName: item.plan_name,
          grams: item.grams,
          feedType: item.feed_type,
          enabled: item.enabled,
          timezone: item.timezone,
          slots: this.mapSlots(item.slots),
        };
        result.push(plan);
      }
    }
    return result;
  }

  async fetchDashboardSummary(): Promise<DashboardSummary> {
    const response = await this.request<DashboardSummaryResponseItem>(httpClient.RequestMethod.GET, '/dashboard/summary');
    const dto: DashboardSummary = {
      householdName: response.household_name,
      lastSync: response.last_sync,
      stats: {
        onlineDevices: response.stats.online_devices,
        enabledPlans: response.stats.enabled_plans,
        todayFedGrams: response.stats.today_fed_grams,
        nextFeedingTime: response.stats.next_feeding_time,
      },
    };
    return dto;
  }

  async fetchAlerts(): Promise<AlertItem[]> {
    const response = await this.request<ApiResponse<AlertResponseItem[]>>(httpClient.RequestMethod.GET, '/alerts/');
    const result: AlertItem[] = [];
    const list = response.data;
    if (list) {
      for (let index = 0; index < list.length; index++) {
        const item = list[index];
        const alert: AlertItem = {
          id: item.id,
          alertType: item.alert_type,
          level: item.level,
          message: item.message,
          triggeredAt: item.triggered_at,
          status: item.status,
        };
        result.push(alert);
      }
    }
    return result;
  }

  async ignoreAlert(alertId: number): Promise<void> {
    const path = '/alerts/' + alertId.toString() + '/ignore';
    await this.request<ApiResponse<object>>(httpClient.RequestMethod.POST, path);
  }

  async fetchPets(): Promise<PetProfile[]> {
    const response = await this.request<ApiResponse<PetResponseItem[]>>(httpClient.RequestMethod.GET, '/pets/');
    const result: PetProfile[] = [];
    const list = response.data;
    if (list) {
      for (let index = 0; index < list.length; index++) {
        const item = list[index];
        const pet: PetProfile = {
          id: item.id,
          name: item.name,
          species: item.species,
          breed: item.breed,
          avatar: item.avatar,
        };
        result.push(pet);
      }
    }
    return result;
  }

  async fetchNotificationPreferences(): Promise<NotificationPreference[]> {
    const response = await this.request<ApiResponse<NotificationPreferenceResponseItem[]>>(
      httpClient.RequestMethod.GET,
      '/notifications/',
    );
    const result: NotificationPreference[] = [];
    const list = response.data;
    if (list) {
      for (let index = 0; index < list.length; index++) {
        const item = list[index];
        const pref: NotificationPreference = {
          id: item.id,
          channel: item.channel,
          quietHours: item.quiet_hours,
          enabled: item.enabled,
        };
        result.push(pref);
      }
    }
    return result;
  }

  async updateNotificationPreference(pref: NotificationPreference): Promise<void> {
    const payload: NotificationPreferencePayload = {
      channel: pref.channel,
      quiet_hours: pref.quietHours,
      enabled: pref.enabled,
    };
    await this.request<ApiResponse<NotificationPreferenceResponseItem>>(httpClient.RequestMethod.POST, '/notifications/', payload);
  }

  async updateFeedingPlanEnabled(planId: number, enabled: boolean): Promise<void> {
    const path = '/feeding-plans/' + planId.toString();
    const payload: FeedingPlanUpdatePayload = { enabled: enabled };
    await this.request<ApiResponse<object>>(httpClient.RequestMethod.PUT, path, payload);
  }

  async fetchMetrics(petId: number, metric: string, range: string): Promise<MetricPoint[]> {
    const queryPairs: QueryPair[] = [
      { key: 'metric', value: metric },
      { key: 'range', value: range },
    ];
    const path = '/metrics/pets/' + petId.toString();
    const response = await this.request<ApiResponse<MetricResponseItem[]>>(
      httpClient.RequestMethod.GET,
      path,
      undefined,
      queryPairs,
    );
    const result: MetricPoint[] = [];
    const list = response.data;
    if (list) {
      for (let index = 0; index < list.length; index++) {
        const item = list[index];
        const point: MetricPoint = {
          metric: item.metric,
          value: item.value,
          timestamp: item.recorded_at,
        };
        result.push(point);
      }
    }
    return result;
  }

  async simulatePlan(planId: number): Promise<string[]> {
    const path = '/feeding-plans/' + planId.toString() + '/simulate';
    const response = await this.request<ApiResponse<string[]>>(httpClient.RequestMethod.POST, path);
    return response.data || [];
  }

  async skipPlanOnce(planId: number): Promise<void> {
    const path = '/feeding-plans/' + planId.toString() + '/skip';
    await this.request<ApiResponse<object>>(httpClient.RequestMethod.POST, path);
  }

  async sendFeedCommand(deviceId: number, grams: number): Promise<void> {
    const path = '/devices/' + deviceId.toString() + '/commands/feed';
    const payload: FeedCommandPayload = { grams: grams };
    await this.request<ApiResponse<object>>(httpClient.RequestMethod.POST, path, payload);
  }

  async fetchFeedingTasks(planId: number): Promise<FeedingTask[]> {
    const path = '/feeding-plans/' + planId.toString() + '/tasks';
    const response = await this.request<ApiResponse<FeedingTaskResponseItem[]>>(httpClient.RequestMethod.GET, path);
    const tasks: FeedingTask[] = [];
    const list = response.data;
    if (list) {
      for (let index = 0; index < list.length; index++) {
        tasks.push(this.mapTask(list[index]));
      }
    }
    return tasks;
  }

  async fetchMedicalRecords(petId: number): Promise<MedicalRecord[]> {
    const path = '/pets/' + petId.toString() + '/medical-records';
    const response = await this.request<ApiResponse<MedicalRecordResponseItem[]>>(httpClient.RequestMethod.GET, path);
    const records: MedicalRecord[] = [];
    const list = response.data;
    if (list) {
      for (let index = 0; index < list.length; index++) {
        records.push(this.mapMedicalRecord(list[index]));
      }
    }
    return records;
  }

  private mapSlots(source?: FeedingSlotResponseItem[]): FeedingSlot[] {
    if (!source) {
      return [];
    }
    const slots: FeedingSlot[] = [];
    for (let index = 0; index < source.length; index++) {
      const slot = source[index];
      const mapped: FeedingSlot = {
        time: slot.time,
        grams: slot.grams !== undefined ? slot.grams : 0,
        type: slot.type ? slot.type : 'regular',
      };
      if (slot.weekday !== undefined) {
        mapped.weekday = slot.weekday;
      }
      slots.push(mapped);
    }
    return slots;
  }

  private mapTask(item: FeedingTaskResponseItem): FeedingTask {
    return {
      id: item.id,
      planId: item.plan_id,
      scheduledAt: item.scheduled_at,
      status: item.status,
      result: item.result,
      commandId: item.command_id,
      executedAt: item.executed_at,
      createdAt: item.created_at,
      updatedAt: item.updated_at,
    };
  }

  private mapMedicalRecord(item: MedicalRecordResponseItem): MedicalRecord {
    return {
      id: item.id,
      recordType: item.record_type,
      title: item.title,
      description: item.description,
      scheduledAt: item.scheduled_at,
      status: item.status,
      createdAt: item.created_at,
      updatedAt: item.updated_at,
    };
  }

  private normalizeBaseUrl(url: string): string {
    if (url.length === 0) {
      return DEFAULT_BASE_URL;
    }
    if (url.endsWith('/')) {
      return url.substring(0, url.length - 1);
    }
    return url;
  }

  private buildRequestHeader(): HttpHeader {
    const header: HttpHeader = { 'Content-Type': 'application/json' };
    if (this.token.length > 0) {
      header.Authorization = 'Bearer ' + this.token;
    }
    return header;
  }

  private async request<T>(
    method: httpClient.RequestMethod,
    path: string,
    body?: object,
    query?: QueryPair[],
  ): Promise<T> {
    let url = this.baseUrl + path;
    if (query) {
      const segments: string[] = [];
      for (let index = 0; index < query.length; index++) {
        const pair = query[index];
        segments.push(encodeURIComponent(pair.key) + '=' + encodeURIComponent(pair.value));
      }
      if (segments.length > 0) {
        url = url + '?' + segments.join('&');
      }
    }
    const requestHeader = this.buildRequestHeader();
    const options: httpClient.HttpRequestOptions = {
      method,
      header: requestHeader,
      expectDataType: httpClient.HttpDataType.STRING,
      connectTimeout: 5000,
      readTimeout: 10000,
    };
    if (body) {
      options.extraData = JSON.stringify(body);
    }
    const response = await this.httpRequest.request(url, options);
    if (response.responseCode >= 400) {
      throw new Error('HTTP ' + response.responseCode);
    }
    if (!response.result) {
      throw new Error('Empty response');
    }
    const text = response.result as string;
    return JSON.parse(text) as T;
  }
}
