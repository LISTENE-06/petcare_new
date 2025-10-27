export interface TokenPair {
  accessToken: string;
  refreshToken: string;
  expiresIn: number;
}

export interface DeviceSummary {
  id: number;
  name: string;
  room?: string;
  status: string;
  lastSeen?: string;
}

export interface FeedingSlot {
  time: string;
  grams: number;
  type: string;
  weekday?: number;
}

export interface FeedingPlanSummary {
  id: number;
  petId: number;
  deviceId: number;
  planName: string;
  grams: number;
  feedType: string;
  enabled: boolean;
  timezone: string;
  slots: FeedingSlot[];
}

export interface FeedingTask {
  id: number;
  planId: number;
  scheduledAt: string;
  status: string;
  result?: string;
  commandId?: number;
  executedAt?: string;
  createdAt: string;
  updatedAt: string;
}

export interface AlertItem {
  id: number;
  alertType: string;
  level: string;
  message: string;
  triggeredAt: string;
  status: string;
}

export interface PetProfile {
  id: number;
  name: string;
  species: string;
  breed?: string;
  avatar?: string;
}

export interface NotificationPreference {
  id: number;
  channel: string;
  quietHours?: string;
  enabled: boolean;
}

export interface MetricPoint {
  metric: string;
  value: number;
  timestamp: string;
}

export interface MedicalRecord {
  id: number;
  recordType: string;
  title: string;
  description?: string;
  scheduledAt?: string;
  status: string;
  createdAt: string;
  updatedAt: string;
}

export interface DashboardStats {
  onlineDevices: number;
  enabledPlans: number;
  todayFedGrams: number;
  nextFeedingTime?: string;
}

export interface DashboardSummary {
  householdName: string;
  lastSync: string;
  stats: DashboardStats;
}
