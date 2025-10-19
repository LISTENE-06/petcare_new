import { ApiClient } from '../common/api/ApiClient';
import {
  AlertItem,
  DeviceSummary,
  FeedingPlanSummary,
  FeedingSlot,
  FeedingTask,
  MedicalRecord,
  MetricPoint,
  NotificationPreference,
  PetProfile,
  TokenPair,
} from '../common/api/ApiTypes';
import preferences from '@ohos.data.preferences';
import { GlobalContext } from '../common/utils/GlobalContext';



const VIEW_DASHBOARD: number = 0;

const VIEW_FEEDING: number = 1;

const VIEW_HEALTH: number = 2;

const VIEW_PETS: number = 3;

const VIEW_NOTIFICATIONS: number = 4;

const VIEW_SETTINGS: number = 5;

interface PlanTaskGroup {
  planId: number;
  tasks: FeedingTask[];
}

interface ToneStyle {
  text: string;
  background: string;
}

interface NavigationMeta {
  title: string;
  subtitle: string;
}

const PREF_FILE: string = 'petcare_prefs';
const PREF_KEY_ACCESS: string = 'accessToken';
const PREF_KEY_REFRESH: string = 'refreshToken';
const PREF_KEY_USERNAME: string = 'username';
const PREF_KEY_BASE_URL: string = 'baseUrl';
const PREF_KEY_EXPIRES: string = 'expiresIn';



@Entry

@Component

struct Index {

  private api: ApiClient = ApiClient.getInstance();



  @State private username: string = '';

  @State private password: string = '';

  @State private tokens?: TokenPair = undefined;

  @State private isLoading: boolean = false;
  @State private feedingDeviceId: number = -1; // 正在投喂的设备ID
  @State private simulatingPlanId: number = -1; // 正在模拟的计划ID

  @State private statusMessage: string = '';

  @State private activeView: number = VIEW_DASHBOARD;

  @State private apiBaseUrl: string = ApiClient.getInstance().getBaseUrl();



  @State private devices: DeviceSummary[] = [];

  @State private plans: FeedingPlanSummary[] = [];

  @State private tasksByPlan: PlanTaskGroup[] = [];

  @State private alerts: AlertItem[] = [];

  @State private pets: PetProfile[] = [];

  @State private preferences: NotificationPreference[] = [];

  @State private weightMetrics: MetricPoint[] = [];

  @State private intakeMetrics: MetricPoint[] = [];

  @State private activityMetrics: MetricPoint[] = [];

  @State private simulatedSlots: string[] = [];

  @State private selectedPetId: number = -1;

  @State private medicalRecords: MedicalRecord[] = [];
  @State private topInset: number = 0;
  @State private isRefreshing: boolean = false;

  private preferenceStore?: preferences.Preferences;
  private hasRestoredSession: boolean = false;
  private navItems: number[] = [VIEW_DASHBOARD, VIEW_FEEDING, VIEW_HEALTH, VIEW_PETS, VIEW_NOTIFICATIONS, VIEW_SETTINGS];

  async aboutToAppear(): Promise<void> {
    const inset: number = GlobalContext.getAvoidInset();
    if (this.topInset !== inset) {
      this.topInset = inset;
    }
    if (!this.hasRestoredSession) {
      await this.restoreSession();
      this.hasRestoredSession = true;
    }
  }



  build() {
    Column({ space: 0 }) {
      if (!this.tokens) {
        Scroll() {
          Column({ space: 16 }) {
            this.LoginSection();
            if (this.statusMessage.length > 0) {
              Text(this.statusMessage)
                .fontSize(12)
                .fontColor('#666666');
            }
          }
          .padding({ left: 16, right: 16, top: this.topInset + 16, bottom: 24 });
        }
        .scrollBar(BarState.Off)
        .clip(false)
        .layoutWeight(1);
      } else {
        Refresh({
          refreshing: this.isRefreshing,
        }) {
          Scroll() {
            Column({ space: 16 }) {
              Column({ space: 16 }) {
                this.ToolbarSection();
              }
              .clip(false);

              Blank(24);

              this.ContentSection();
              if (this.statusMessage.length > 0) {
                Text(this.statusMessage)
                  .fontSize(12)
                  .fontColor('#666666');
              }
            }
            .padding({ left: 16, right: 16, top: this.topInset + 16, bottom: 24 });
          }
          .scrollBar(BarState.Off)
          .clip(false);
        }
        .onRefreshing(() => this.onRefresh())
        .layoutWeight(1);
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FB');
  }



  @Builder

  private LoginSection() {

    Column({ space: 20 }) {

      Image($r('app.media.icon_dashboard'))

        .width(80)

        .height(80);

      Column({ space: 6 }) {

        Text('宠物关怀助手')

          .fontSize(28)

          .fontWeight(FontWeight.Bold)

          .fontColor('#1C1F33');

        Text('输入云端帐号信息开启管理控制台')

          .fontSize(14)

          .fontColor('#5C6075');

      }

      Column({ space: 12 }) {

        TextInput({ placeholder: '账号（邮箱）', text: this.username })
          .onChange((value: string) => this.username = value);

        TextInput({ placeholder: '密码', text: this.password })
          .onChange((value: string) => this.password = value);

        TextInput({ placeholder: 'API 基础地址', text: this.apiBaseUrl })
          .onChange((value: string) => this.apiBaseUrl = value);

      }

      Button(this.isLoading ? '正在登录...' : '登录')

        .backgroundColor('#4F6EF7')

        .fontColor('#FFFFFF')

        .borderRadius(24)

        .padding({ left: 30, right: 30 })

        .onClick(async () => await this.handleLogin());

    }

    .padding(32)

    .backgroundColor('#FFFFFF')

    .borderRadius(24)

    .shadow({ color: '#1F2A5520', radius: 24, offsetX: 0, offsetY: 12 });

  }



  @Builder
  private ToolbarSection() {
    Column({ space: 16 }) {
      Column({ space: 6 }) {
        Text('宠物关怀中心')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1C1F33');
        Text('选择功能卡片快速了解最新动态')
          .fontSize(14)
          .fontColor('#5C6075');
      }

      Scroll() {
        Row({ space: 12 }) {
          ForEach(this.navItems, (viewId: number) => {
            this.NavigationCard(viewId);
          }, (viewId: number) => viewId.toString());
        }
        .padding({ left: 4, right: 4 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off);
    }
  }

  @Builder
  private NavigationCard(viewId: number) {
    this.NavigationCardContent(
      this.navMeta(viewId),
      this.navIcon(viewId),
      this.activeView === viewId,
      viewId
    );
  }

  @Builder
  private NavigationCardContent(meta: NavigationMeta, icon: Resource, active: boolean, viewId: number) {
    Column({ space: 12 }) {
      Image(icon)
        .width(56)
        .height(56);
      Text(meta.title)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(active ? '#FFFFFF' : '#1C1F33');
      Text(meta.subtitle)
        .fontSize(12)
        .fontColor(active ? '#F1F3FF' : '#5C6075');
    }
    .padding({ top: 20, bottom: 20, left: 24, right: 24 })
    .width(200)
    .clip(false)
    .backgroundColor(active ? '#4F6EF7' : '#FFFFFF')
    .borderRadius(24)
    .shadow({ color: '#1F2A5525', radius: 20, offsetX: 0, offsetY: 10 })
    .onClick(() => this.switchView(viewId));
  }

  @Builder

  private ContentSection() {

    Column({ space: 16 }) {
      Blank(24);

      if (this.isLoading) {

        Text('正在加载数据...')

          .fontSize(14)

          .fontColor('#444444');

      }

      if (this.activeView === VIEW_DASHBOARD) {

        this.DashboardView();

      } else if (this.activeView === VIEW_FEEDING) {

        this.FeedingView();

      } else if (this.activeView === VIEW_HEALTH) {

        this.HealthView();

      } else if (this.activeView === VIEW_PETS) {

        this.PetView();

      } else if (this.activeView === VIEW_NOTIFICATIONS) {

        this.NotificationView();

      } else {

        this.SettingsView();

      }

    }

  }

  @Builder
  private DashboardView() {
    Column({ space: 20 }) {
      Column({ space: 16 }) {
        Row({ space: 12 }) {
          Image($r('app.media.icon_dashboard'))
            .width(48)
            .height(48);
          Column({ space: 4 }) {
            Text('今日概览')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1C1F33');
            Text('快速掌握设备状态与提醒数量')
              .fontSize(12)
              .fontColor('#5C6075');
          }
        }
        this.SummaryStrip(
          this.devices.length,
          this.onlineDeviceCount(),
          this.enabledPlanCount(),
          this.alerts.length,
        );
      }
      .padding({ top: 24, bottom: 24, left: 24, right: 24 })
      .backgroundColor('#FFFFFF')
      .borderRadius(24)
      .shadow({ color: '#1F2A5520', radius: 20, offsetX: 0, offsetY: 12 });

      Column({ space: 16 }) {
        Row({ space: 12 }) {
          Image($r('app.media.icon_pets'))
            .width(48)
            .height(48);
          Column({ space: 4 }) {
            Text('智能设备')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1C1F33');
            Text('查看喂食器在线状态与最近在线时间')
              .fontSize(12)
              .fontColor('#5C6075');
          }
        }
        if (this.devices.length === 0) {
          this.EmptyState('暂无设备，请前往系统设置添加。');
        } else {
          Column({ space: 16 }) {
            ForEach(this.devices, (device: DeviceSummary) => {
              this.DeviceCard(device);
            }, (device: DeviceSummary) => device.id.toString());
          }
        }
      }
      .padding({ top: 24, bottom: 24, left: 24, right: 24 })
      .backgroundColor('#FFFFFF')
      .borderRadius(24)
      .shadow({ color: '#1F2A5520', radius: 20, offsetX: 0, offsetY: 12 });

      Column({ space: 16 }) {
        Row({ space: 12 }) {
          Image($r('app.media.icon_notifications'))
            .width(48)
            .height(48);
          Column({ space: 4 }) {
            Text('最新提醒')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1C1F33');
            Text('关注喂食异常、设备状态及系统消息')
              .fontSize(12)
              .fontColor('#5C6075');
          }
        }
        if (this.alerts.length === 0) {
          this.EmptyState('暂无提醒，状态一切正常。');
        } else {
          Column({ space: 16 }) {
            ForEach(this.alerts, (alertItem: AlertItem) => {
              this.AlertCard(alertItem);
            }, (alertItem: AlertItem) => alertItem.id.toString());
          }
        }
      }
      .padding({ top: 24, bottom: 24, left: 24, right: 24 })
      .backgroundColor('#FFFFFF')
      .borderRadius(24)
      .shadow({ color: '#1F2A5520', radius: 20, offsetX: 0, offsetY: 12 });
    }
  }

  @Builder
  private SummaryStrip(totalDevices: number, activeDevices: number, enabledPlans: number, alertCount: number) {
    Column({ space: 12 }) {
      Row({ space: 12 }) {
        this.StatisticCard('设备总数', totalDevices.toString(), '#EEF2FF', '#4F6EF7', $r('app.media.icon_dashboard'));
        this.StatisticCard('在线设备', activeDevices.toString(), '#E6F7EF', '#1E9D65', $r('app.media.icon_pets'));
      }
      Row({ space: 12 }) {
        this.StatisticCard('启用计划', enabledPlans.toString(), '#FFF0E5', '#FF944D', $r('app.media.icon_feeding'));
        this.StatisticCard('待处理提醒', alertCount.toString(), '#FDEEEF', '#E74C3C', $r('app.media.icon_notifications'));
      }
    }
  }

  @Builder
  private StatisticCard(title: string, value: string, backdrop: string, accent: string, icon: Resource) {
    Column({ space: 12 }) {
      Image(icon)
        .width(36)
        .height(36);
      Text(title)
        .fontSize(14)
        .fontColor(accent);
      Text(value)
        .fontSize(32)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1C1F33');
    }
    .padding({ top: 24, bottom: 24, left: 24, right: 24 })
    .backgroundColor(backdrop)
    .borderRadius(24)
    .shadow({ color: '#1F2A5515', radius: 18, offsetX: 0, offsetY: 8 })
    .layoutWeight(1);
  }

  @Builder
  private DeviceCard(device: DeviceSummary) {
    Column({ space: 16 }) {
      Row({ space: 12 }) {
        Image($r('app.media.icon_pets'))
          .width(48)
          .height(48);
        Column({ space: 6 }) {
          Text(device.name)
            .fontSize(18)
            .fontWeight(FontWeight.Medium);
          if (device.room) {
            Text('所在位置：' + device.room)
              .fontColor('#6F728C')
              .fontSize(13);
          }
          Text('设备编号：' + device.id.toString())
            .fontColor('#8E90A6')
            .fontSize(12);
        }
        .layoutWeight(1);

        this.StatusPill(
          this.statusLabel(device.status),
          this.statusToneFor(device.status)
        );
      }

      if (device.lastSeen) {
        Text('最近在线：' + device.lastSeen)
          .fontColor('#8E90A6')
          .fontSize(12);
      }

      Button(this.feedingDeviceId === device.id ? '投喂中...' : '立即投喂 20g')
        .backgroundColor('#4F6EF7')
        .fontColor('#FFFFFF')
        .borderRadius(24)
        .padding({ left: 20, right: 20 })
        .enabled(this.feedingDeviceId !== device.id)
        .onClick(async () => await this.feedDevice(device.id));
    }
    .padding({ top: 22, bottom: 22, left: 22, right: 22 })
    .backgroundColor('#F9FAFF')
    .borderRadius(24)
    .shadow({ color: '#1F2A5515', radius: 18, offsetX: 0, offsetY: 8 });
  }

  @Builder
  private AlertCard(alertItem: AlertItem) {
    Column({ space: 16 }) {
      Row({ space: 12 }) {
        Image($r('app.media.icon_notifications'))
          .width(44)
          .height(44);
        Column({ space: 4 }) {
          Text('提醒类型：' + this.beautifyKey(alertItem.alertType))
            .fontSize(16)
            .fontWeight(FontWeight.Medium);
          Text('编号：' + alertItem.id.toString())
            .fontColor('#8E90A6')
            .fontSize(12);
        }
        .layoutWeight(1);

        this.StatusPill(
          this.alertLevelLabel(alertItem.level),
          this.alertToneFor(alertItem.level)
        );
      }
      if (alertItem.message) {
        Text(alertItem.message)
          .fontColor('#1C1F33')
          .fontSize(14);
      }
      Text('触发时间：' + alertItem.triggeredAt)
        .fontColor('#8E90A6')
        .fontSize(12);
    }
    .padding({ top: 20, bottom: 20, left: 22, right: 22 })
    .backgroundColor('#FFF7F8')
    .borderRadius(24)
    .shadow({ color: '#1F2A5515', radius: 18, offsetX: 0, offsetY: 8 });
  }

  @Builder
  private StatusPill(label: string, tone: ToneStyle) {
    Text(label)
      .fontSize(12)
      .fontColor(tone.text)
      .padding({ left: 10, right: 10, top: 4, bottom: 4 })
      .backgroundColor(tone.background)
      .borderRadius(12);
  }

  private statusLabel(status: string | undefined): string {
    if (!status || status.length === 0) {
      return '未知状态';
    }
    const normalized: string = status.toLowerCase();
    if (normalized === 'online') {
      return '在线';
    }
    if (normalized === 'offline') {
      return '离线';
    }
    if (normalized === 'enabled' || normalized === 'active') {
      return '已启用';
    }
    if (normalized === 'disabled') {
      return '已禁用';
    }
    if (normalized === 'paused') {
      return '已暂停';
    }
    return this.capitalizeWords(status);
  }

  private alertLevelLabel(level: string): string {
    if (!level || level.length === 0) {
      return '提醒';
    }
    const normalized: string = level.toLowerCase();
    if (normalized === 'critical' || normalized === 'high') {
      return '高优先级';
    }
    if (normalized === 'warning' || normalized === 'medium') {
      return '警告';
    }
    if (normalized === 'info' || normalized === 'low') {
      return '提醒';
    }
    return this.capitalizeWords(level);
  }

  private beautifyKey(value: string | undefined): string {
    if (!value || value.length === 0) {
      return '未知';
    }
    const replaced = value.replace(/[_-]/g, ' ');
    return this.capitalizeWords(replaced);
  }

  private capitalizeWords(value: string): string {
    return value.split(/\s+/).map((part: string) => this.capitalize(part)).join(' ');
  }

  private taskStatusLabel(status: string): string {
    const normalized = status ? status.toLowerCase() : '';
    if (normalized === 'success' || normalized === 'completed') {
      return '已完成';
    }
    if (normalized === 'pending' || normalized === 'scheduled') {
      return '待执行';
    }
    if (normalized === 'failed' || normalized === 'error') {
      return '失败';
    }
    return this.capitalizeWords(status);
  }

  private medicalStatusLabel(status: string): string {
    const normalized = status ? status.toLowerCase() : '';
    if (normalized === 'completed') {
      return '已完成';
    }
    if (normalized === 'scheduled') {
      return '已预约';
    }
    if (normalized === 'in_progress' || normalized === 'ongoing') {
      return '进行中';
    }
    if (normalized === 'cancelled') {
      return '已取消';
    }
    return this.capitalizeWords(status);
  }

  @Builder
  private FeedingView() {
    Column({ space: 20 }) {
      Column({ space: 16 }) {
        Row({ space: 12 }) {
          Image($r('app.media.icon_feeding'))
            .width(48)
            .height(48);
          Column({ space: 4 }) {
            Text('喂食计划')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1C1F33');
            Text('管理定时喂食规则与执行记录')
              .fontSize(12)
              .fontColor('#5C6075');
          }
        }
        if (this.plans.length === 0) {
          this.EmptyState('暂无喂食计划，请在后台新增。');
        } else {
          Column({ space: 16 }) {
            ForEach(this.plans, (plan: FeedingPlanSummary, index?: number) => {
              this.PlanCard(plan);
            }, (plan: FeedingPlanSummary, index?: number) => {
              if (plan.id !== undefined && plan.id !== null) {
                return plan.id.toString();
              }
              return index !== undefined ? 'plan-' + index.toString() : 'plan';
            });
          }
        }
      }
      .padding({ top: 24, bottom: 24, left: 24, right: 24 })
      .backgroundColor('#FFFFFF')
      .borderRadius(24)
      .shadow({ color: '#1F2A5520', radius: 20, offsetX: 0, offsetY: 12 });

      if (this.simulatedSlots.length > 0) {
        Column({ space: 16 }) {
          Row({ space: 12 }) {
            Image($r('app.media.icon_feeding'))
              .width(48)
              .height(48);
            Column({ space: 4 }) {
              Text('未来 24 小时预览')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#1C1F33');
              Text('快速了解下一次喂食时间与剂量')
                .fontSize(12)
                .fontColor('#5C6075');
            }
          }
          this.SimulatedPreviewList();
        }
        .padding({ top: 24, bottom: 24, left: 24, right: 24 })
        .backgroundColor('#FFFFFF')
        .borderRadius(24)
        .shadow({ color: '#1F2A5520', radius: 20, offsetX: 0, offsetY: 12 });
      }
    }
  }

  @Builder
  private PlanCard(plan: FeedingPlanSummary) {
    Column({ space: 16 }) {
      Row({ space: 12 }) {
        Image($r('app.media.icon_feeding'))
          .width(44)
          .height(44);
        Column({ space: 6 }) {
          Text(plan.planName)
            .fontSize(17)
            .fontWeight(FontWeight.Medium);
          Text('喂食类型：' + this.beautifyKey(plan.feedType) + ' · ' + this.planGramLabel(plan.grams))
            .fontColor('#6F728C')
            .fontSize(12);
          Text('时区：' + plan.timezone)
            .fontColor('#8E90A6')
            .fontSize(12);
        }
        .layoutWeight(1);

        this.StatusPill(
          plan.enabled ? '已启用' : '已暂停',
          plan.enabled ? this.tonePositive() : this.toneWarning()
        );
      }
      Text(plan.enabled ? '自动投喂已开启，将按计划执行。' : '当前计划已暂停，不会触发自动投喂。')
        .fontColor('#8E90A6')
        .fontSize(12);
      if (this.hasPlanSlots(plan.slots)) {
        this.PlanSlotListView(this.normalizeSlots(plan.slots));
      }
      Button(this.simulatingPlanId === plan.id ? '模拟中...' : '模拟未来 24 小时')
        .backgroundColor('#4F6EF7')
        .fontColor('#FFFFFF')
        .borderRadius(22)
        .padding({ left: 18, right: 18 })
        .enabled(this.simulatingPlanId !== plan.id)
        .onClick(async () => await this.simulatePlan(plan.id));
      this.PlanTaskList(plan.id);
    }
    .padding({ top: 22, bottom: 22, left: 22, right: 22 })
    .backgroundColor('#FFF7ED')
    .borderRadius(24)
    .shadow({ color: '#1F2A5515', radius: 18, offsetX: 0, offsetY: 8 });
  }

  @Builder
  private PlanSlotListView(slots: FeedingSlot[]) {
    Column({ space: 6 }) {
      Text('喂食时段')
        .fontColor('#6F728C')
        .fontSize(12);
      Column({ space: 4 }) {
        ForEach(slots, (slot: FeedingSlot, index?: number) => {
          this.PlanSlotRow(slot);
        }, (slot: FeedingSlot, index?: number) => {
          const hasWeekday: boolean = slot.weekday !== undefined && slot.weekday !== null;
          let keySuffix: string = '';
          if (hasWeekday) {
            keySuffix = '-' + `${slot.weekday}`;
          }
          let baseKey = 'slot';
          if (slot.time && slot.time.length > 0) {
            baseKey = slot.time;
          } else if (index !== undefined) {
            baseKey = 'slot-' + index.toString();
          }
          return baseKey + keySuffix;
        });
      }
    }
  }

  @Builder
  private PlanTaskList(planId: number) {
    if (this.tasksForPlan(planId).length === 0) {
      Text('暂无历史任务记录。')
        .fontColor('#8E90A6')
        .fontSize(12);
    } else {
      Column({ space: 6 }) {
        Text('近期执行记录')
          .fontColor('#6F728C')
          .fontSize(12);
        Column({ space: 6 }) {
          ForEach(this.tasksForPlan(planId), (task: FeedingTask) => {
            this.PlanTaskRow(task);
          }, (task: FeedingTask) => task.id.toString());
        }
      }
    }
  }

  @Builder
  private PlanTaskRow(task: FeedingTask) {
    Column({ space: 4 }) {
      Row({ space: 8 }) {
        Text(this.formatDateTime(task.scheduledAt))
          .fontSize(12)
          .fontColor('#1C1F33')
          .layoutWeight(1);
        this.StatusPill(this.taskStatusLabel(task.status), this.toneForTaskStatus(task.status));
      }
      if (task.result) {
        Text(task.result)
          .fontColor('#6F728C')
          .fontSize(12);
      } else {
        Text('等待设备反馈')
          .fontColor('#8E90A6')
          .fontSize(12);
      }
    }
    .padding({ top: 10, bottom: 10, left: 12, right: 12 })
    .backgroundColor('#F7F8FF')
    .borderRadius(12);
  }

  @Builder
  private SimulatedPreviewList() {
    Column({ space: 8 }) {
      ForEach(this.simulatedSlots, (slot: string) => {
        Row({ space: 10 }) {
          Image($r('app.media.icon_feeding'))
            .width(28)
            .height(28);
          Text(slot)
            .fontColor('#1C1F33')
            .fontSize(14);
        }
        .padding({ top: 6, bottom: 6 })
        .backgroundColor('#F7F8FF')
        .borderRadius(16);
      }, (slot: string) => slot);
    }
  }

  @Builder
  private HealthView() {
    Column({ space: 20 }) {
      Column({ space: 16 }) {
        Row({ space: 12 }) {
          Image($r('app.media.icon_health'))
            .width(48)
            .height(48);
          Column({ space: 4 }) {
            Text('健康仪表盘')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1C1F33');
            Text('选择宠物查看最新体重、摄入与活动数据')
              .fontSize(12)
              .fontColor('#5C6075');
          }
        }
        if (this.pets.length === 0) {
          this.EmptyState('暂无宠物档案，请先添加。');
        } else {
          Scroll() {
            Row({ space: 10 }) {
              ForEach(this.pets, (pet: PetProfile) => {
                Button(pet.name)
                  .backgroundColor(this.selectedPetId === pet.id ? '#4F6EF7' : '#E6E9FF')
                  .fontColor(this.selectedPetId === pet.id ? '#FFFFFF' : '#1A1A1A')
                  .borderRadius(20)
                  .padding({ left: 18, right: 18 })
                  .onClick(() => { this.selectPet(pet.id); });
              }, (pet: PetProfile) => pet.id.toString());
            }
            .padding({ top: 4, bottom: 4 })
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off);
          this.MetricCard($r('app.media.icon_health'), '体重（kg）', this.recentMetrics(this.weightMetrics), '#4F6EF7', 'kg');
          this.MetricCard($r('app.media.icon_feeding'), '摄入量（g）', this.recentMetrics(this.intakeMetrics), '#FF944D', 'g');
          this.MetricCard($r('app.media.icon_dashboard'), '活动评分', this.recentMetrics(this.activityMetrics), '#34A853', '分');
        }
      }
      .padding({ top: 24, bottom: 24, left: 24, right: 24 })
      .backgroundColor('#FFFFFF')
      .borderRadius(24)
      .shadow({ color: '#1F2A5520', radius: 20, offsetX: 0, offsetY: 12 });
    }
  }

  @Builder
  private MetricCard(icon: Resource, title: string, metrics: MetricPoint[], accent: string, unit: string) {
    Column({ space: 12 }) {
      Row({ space: 12 }) {
        Image(icon)
          .width(40)
          .height(40);
        Text(title)
          .fontWeight(FontWeight.Medium)
          .fontSize(16);
        this.AccentDot(accent);
      }
      if (metrics.length === 0) {
        this.EmptyState('暂无数据');
      } else {
        Column({ space: 8 }) {
          ForEach(metrics, (point: MetricPoint) => {
            Row({ space: 10 }) {
              Text(this.formatDateTime(point.timestamp))
                .fontColor('#6F728C')
                .fontSize(12)
                .layoutWeight(1);
              Text(point.value.toString() + ' ' + unit)
                .fontWeight(FontWeight.Medium)
                .fontColor('#1C1F33');
            }
          }, (point: MetricPoint) => point.timestamp);
        }
      }
    }
    .padding({ top: 22, bottom: 22, left: 22, right: 22 })
    .backgroundColor('#F7FFFB')
    .borderRadius(24)
    .shadow({ color: '#1F2A5510', radius: 18, offsetX: 0, offsetY: 8 });
  }

  @Builder
  private AccentDot(color: string) {
    Text('o')
      .fontSize(12)
      .fontWeight(FontWeight.Bold)
      .fontColor(color);
  }

  @Builder
  private PetView() {
    Column({ space: 20 }) {
      Column({ space: 16 }) {
        Row({ space: 12 }) {
          Image($r('app.media.icon_pets'))
            .width(48)
            .height(48);
          Column({ space: 4 }) {
            Text('宠物档案')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1C1F33');
            Text('查看宠物基础信息并快速切换关注对象')
              .fontSize(12)
              .fontColor('#5C6075');
          }
        }
        if (this.pets.length === 0) {
          this.EmptyState('暂无宠物档案，请在后台创建。');
        } else {
          Column({ space: 16 }) {
            ForEach(this.pets, (pet: PetProfile) => {
              this.PetCard(pet);
            }, (pet: PetProfile) => pet.id.toString());
          }
        }
      }
      .padding({ top: 24, bottom: 24, left: 24, right: 24 })
      .backgroundColor('#FFFFFF')
      .borderRadius(24)
      .shadow({ color: '#1F2A5520', radius: 20, offsetX: 0, offsetY: 12 });

      if (this.selectedPetId >= 0) {
        Column({ space: 16 }) {
          Row({ space: 12 }) {
            Image($r('app.media.icon_health'))
              .width(48)
              .height(48);
            Column({ space: 4 }) {
              Text('医疗记录')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#1C1F33');
              Text('同步诊疗情况与随访提醒，帮助及时跟进')
                .fontSize(12)
                .fontColor('#5C6075');
            }
          }
          this.MedicalRecordsSection();
        }
        .padding({ top: 24, bottom: 24, left: 24, right: 24 })
        .backgroundColor('#FFFFFF')
        .borderRadius(24)
        .shadow({ color: '#1F2A5520', radius: 20, offsetX: 0, offsetY: 12 });
      }
    }
  }

  @Builder
  private PetCard(pet: PetProfile) {
    Column({ space: 14 }) {
      Row({ space: 12 }) {
        this.AvatarBubble(pet.name);
        Column({ space: 4 }) {
          Text(pet.name)
            .fontSize(17)
            .fontWeight(FontWeight.Medium);
          Text(pet.breed ? '品种：' + pet.species + ' · ' + pet.breed : '物种：' + pet.species)
            .fontColor('#6F728C')
            .fontSize(12);
        }
        .layoutWeight(1);
        if (this.isSelectedPet(pet.id)) {
          this.StatusPill('正在查看', this.toneInfo());
        }
      }
      Text('设备数据将自动同步至该宠物档案。')
        .fontColor('#8E90A6')
        .fontSize(12);
      Button(this.isSelectedPet(pet.id) ? '当前已选' : '切换查看')
        .backgroundColor(this.isSelectedPet(pet.id) ? '#4F6EF7' : '#E6E9FF')
        .fontColor(this.isSelectedPet(pet.id) ? '#FFFFFF' : '#1A1A1A')
        .borderRadius(18)
        .padding({ left: 16, right: 16 })
        .onClick(() => { this.selectPet(pet.id); });
    }
    .padding({ top: 20, bottom: 20, left: 22, right: 22 })
    .backgroundColor(this.isSelectedPet(pet.id) ? '#EEF1FF' : '#FFFFFF')
    .borderRadius(24)
    .shadow({ color: '#1F2A5515', radius: 18, offsetX: 0, offsetY: 8 });
  }

  @Builder
  private AvatarBubble(name: string) {
    Text(this.petInitial(name))
      .fontSize(16)
      .fontWeight(FontWeight.Bold)
      .fontColor('#FFFFFF')
      .width(40)
      .height(40)
      .lineHeight(40)
      .textAlign(TextAlign.Center)
      .backgroundColor('#4F6EF7')
      .borderRadius(20);
  }

  @Builder
  private MedicalRecordsSection() {
    if (this.medicalRecords.length === 0) {
      this.EmptyState('暂无医疗记录。');
    } else {
      Column({ space: 12 }) {
        ForEach(this.medicalRecords, (record: MedicalRecord) => {
          this.MedicalRecordCard(record);
        }, (record: MedicalRecord) => record.id.toString());
      }
    }
  }

  @Builder
  private MedicalRecordCard(record: MedicalRecord) {
    Column({ space: 6 }) {
      Row({ space: 8 }) {
        Text(record.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1);
        this.StatusPill(this.medicalStatusLabel(record.status), this.toneForRecordStatus(record.status));
      }
      Text('类型：' + this.beautifyKey(record.recordType))
        .fontColor('#6F728C')
        .fontSize(12);
      if (record.scheduledAt) {
        Text('预约时间：' + this.formatDateTime(record.scheduledAt))
          .fontColor('#6F728C')
          .fontSize(12);
      }
      if (record.description) {
        Text(record.description)
          .fontColor('#1C1F33')
          .fontSize(13);
      }
    }
    .padding({ top: 14, bottom: 14, left: 16, right: 16 })
    .backgroundColor('#FFFFFF')
    .borderRadius(20)
    .shadow({ color: '#1F2A5515', radius: 18, offsetX: 0, offsetY: 8 });
  }

  @Builder
  private NotificationView() {
    Column({ space: 20 }) {
      Column({ space: 16 }) {
        Row({ space: 12 }) {
          Image($r('app.media.icon_notifications'))
            .width(48)
            .height(48);
          Column({ space: 4 }) {
            Text('通知中心')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1C1F33');
            Text('配置提醒渠道与免打扰时段，保持信息不过载')
              .fontSize(12)
              .fontColor('#5C6075');
          }
        }
        if (this.preferences.length === 0) {
          this.EmptyState('暂无通知偏好，请在设备注册后配置。');
        } else {
          Column({ space: 16 }) {
            ForEach(this.preferences, (pref: NotificationPreference) => {
              this.PreferenceCard(pref);
            }, (pref: NotificationPreference) => pref.id.toString());
          }
        }
      }
      .padding({ top: 24, bottom: 24, left: 24, right: 24 })
      .backgroundColor('#FFFFFF')
      .borderRadius(24)
      .shadow({ color: '#1F2A5520', radius: 20, offsetX: 0, offsetY: 12 });
    }
  }

  @Builder
  private PreferenceCard(pref: NotificationPreference) {
    Column({ space: 14 }) {
      Row({ space: 12 }) {
        Image($r('app.media.icon_notifications'))
          .width(40)
          .height(40);
        Column({ space: 4 }) {
          Text('渠道：' + this.beautifyKey(pref.channel))
            .fontSize(16)
            .fontWeight(FontWeight.Medium);
          if (pref.quietHours) {
            Text('免打扰时段：' + pref.quietHours)
              .fontColor('#6F728C')
              .fontSize(12);
          }
        }
        .layoutWeight(1);

        this.StatusPill(
          pref.enabled ? '已开启' : '已静音',
          pref.enabled ? this.tonePositive() : this.toneWarning()
        );
      }
      Button(pref.enabled ? '关闭渠道' : '开启渠道')
        .backgroundColor(pref.enabled ? '#FF7676' : '#4F6EF7')
        .fontColor('#FFFFFF')
        .borderRadius(20)
        .padding({ left: 18, right: 18 })
        .onClick(async () => await this.togglePreference(pref.id));
    }
    .padding({ top: 20, bottom: 20, left: 22, right: 22 })
    .backgroundColor('#FFFFFF')
    .borderRadius(24)
    .shadow({ color: '#1F2A5515', radius: 18, offsetX: 0, offsetY: 8 });
  }

  @Builder
  private EmptyState(message: string) {
    Row({ space: 10 }) {
      Image($r('app.media.icon_dashboard'))
        .width(28)
        .height(28);
      Text(message)
        .fontColor('#62708F')
        .fontSize(13)
        .layoutWeight(1);
    }
    .padding({ top: 12, bottom: 12, left: 16, right: 16 })
    .backgroundColor('#F2F4FF')
    .borderRadius(18);
  }

  @Builder
  private SettingsView() {
    Column({ space: 20 }) {
      Column({ space: 16 }) {
        Row({ space: 12 }) {
          Image($r('app.media.icon_settings'))
            .width(48)
            .height(48);
          Column({ space: 4 }) {
            Text('系统设置')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1C1F33');
            Text('调整服务连接参数与会话状态')
              .fontSize(12)
              .fontColor('#5C6075');
          }
        }
        TextInput({ placeholder: 'API 基础地址', text: this.apiBaseUrl })
          .onChange((value: string) => this.apiBaseUrl = value);

        Button('保存接口地址')
          .backgroundColor('#4F6EF7')
          .fontColor('#FFFFFF')
          .borderRadius(22)
          .padding({ left: 20, right: 20 })
          .onClick(async () => {
            this.api.setBaseUrl(this.apiBaseUrl);
            await this.persistBaseUrl();
            this.statusMessage = 'API 基础地址已更新';
          });
        Button(this.isLoading ? '正在刷新...' : '刷新数据')
          .backgroundColor('#4F6EF7')
          .fontColor('#FFFFFF')
          .borderRadius(22)
          .padding({ left: 20, right: 20 })
          .onClick(async () => {
            await this.loadAllData();
          });

        Button('退出登录')
          .backgroundColor('#FF6B6B')
          .fontColor('#FFFFFF')
          .borderRadius(22)
          .padding({ left: 20, right: 20 })
          .onClick(async () => await this.logout());
      }
      .padding({ top: 24, bottom: 24, left: 24, right: 24 })
      .backgroundColor('#FFFFFF')
      .borderRadius(24)
      .shadow({ color: '#1F2A5520', radius: 20, offsetX: 0, offsetY: 12 });
    }
  }

  @Builder
  private PlanSlotRow(slot: FeedingSlot) {
    Row({ space: 6 }) {
      Text(this.slotLabel(slot))
        .fontSize(12)
        .fontColor('#1C1F33');
      Text(this.slotGramsLabel(slot))
        .fontColor('#6F728C')
        .fontSize(12);
      Text(this.slotTypeLabel(slot))
        .fontColor('#6F728C')
        .fontSize(12);
    }
  }

  private navMeta(viewId: number): NavigationMeta {
    if (viewId === VIEW_DASHBOARD) {
      return {
        title: '总览看板',
        subtitle: '掌握设备与提醒状态',
      };
    }
    if (viewId === VIEW_FEEDING) {
      return {
        title: '喂食计划',
        subtitle: '安排与执行喂食任务',
      };
    }
    if (viewId === VIEW_HEALTH) {
      return {
        title: '健康指标',
        subtitle: '追踪体重与活动趋势',
      };
    }
    if (viewId === VIEW_PETS) {
      return {
        title: '宠物档案',
        subtitle: '管理宠物资料与病历',
      };
    }
    if (viewId === VIEW_NOTIFICATIONS) {
      return {
        title: '通知中心',
        subtitle: '调整消息提醒偏好',
      };
    }
    return {
      title: '系统设置',
      subtitle: '连接设备与后台服务',
    };
  }

  private navIcon(viewId: number) {
    if (viewId === VIEW_DASHBOARD) {
      return $r('app.media.icon_dashboard');
    }
    if (viewId === VIEW_FEEDING) {
      return $r('app.media.icon_feeding');
    }
    if (viewId === VIEW_HEALTH) {
      return $r('app.media.icon_health');
    }
    if (viewId === VIEW_PETS) {
      return $r('app.media.icon_pets');
    }
    if (viewId === VIEW_NOTIFICATIONS) {
      return $r('app.media.icon_notifications');
    }
    return $r('app.media.icon_settings');
  }
  
  private statusToneFor(status: string | undefined): ToneStyle {
    let normalized: string = '';
    if (status) {
      normalized = status.toLowerCase();
    }
    if (normalized === 'online' || normalized === 'enabled' || normalized === 'active') {
      return this.tonePositive();
    }
    if (normalized === 'offline') {
      return this.toneDanger();
    }
    if (normalized === 'disabled' || normalized === 'paused') {
      return this.toneWarning();
    }
    return this.toneInfo();
  }

  private alertToneFor(level: string): ToneStyle {
    let normalized: string = '';
    if (level) {
      normalized = level.toLowerCase();
    }
    if (normalized === 'critical' || normalized === 'high') {
      return this.toneDanger();
    }
    if (normalized === 'warning' || normalized === 'medium') {
      return this.toneWarning();
    }
    return this.toneInfo();
  }

  private tonePositive(): ToneStyle {
    return this.toneStyle('#0C8C55', '#D9F6E8');
  }

  private toneWarning(): ToneStyle {
    return this.toneStyle('#B36B00', '#FBEAC5');
  }

  private toneDanger(): ToneStyle {
    return this.toneStyle('#B03A2E', '#F9E0DC');
  }

  private toneInfo(): ToneStyle {
    return this.toneStyle('#2F5AF3', '#E5EBFF');
  }

  private toneStyle(textColor: string, backgroundColor: string): ToneStyle {
    const style: ToneStyle = { text: textColor, background: backgroundColor };
    return style;
  }



  private onlineDeviceCount(): number {
    let total: number = 0;
    for (let index = 0; index < this.devices.length; index++) {
      const status = this.devices[index].status;
      if (status && status.toLowerCase() === 'online') {
        total = total + 1;
      }
    }
    return total;
  }

  private enabledPlanCount(): number {
    let total: number = 0;
    for (let index = 0; index < this.plans.length; index++) {
      if (this.plans[index].enabled) {
        total = total + 1;
      }
    }
    return total;
  }

  private petInitial(name: string): string {
    if (name && name.length > 0) {
      return name.charAt(0).toUpperCase();
    }
    return '?';
  }

  private async handleLogin(): Promise<void> {
    if (this.username.length === 0 || this.password.length === 0) {
      this.statusMessage = '请先填写账号和密码';
      return;
    }

    this.api.setBaseUrl(this.apiBaseUrl);
    this.isLoading = true;
    this.statusMessage = '';

    try {
      const tokenResult = await this.api.login(this.username, this.password);
      this.tokens = tokenResult;
      await this.persistBaseUrl();
      await this.persistSession(tokenResult);
      await this.loadAllData();
      this.statusMessage = '登录成功';
    } catch (error) {
      this.tokens = undefined;
      let errorMessage = '登录失败';
      if (error instanceof Error) {
        if (error.message.includes('HTTP 401')) {
          errorMessage = '用户名或密码错误';
        } else if (error.message.includes('HTTP 404')) {
          errorMessage = '服务器地址不正确';
        } else if (error.message.includes('HTTP')) {
          errorMessage = '服务器错误，请稍后重试';
        } else {
          errorMessage = '网络连接失败，请检查网络设置';
        }
      }
      this.statusMessage = errorMessage;
    } finally {
      this.isLoading = false;
    }
  }



  private async onRefresh(): Promise<void> {
    if (this.isRefreshing) {
      return;
    }
    this.isRefreshing = true;
    try {
      await this.loadAllData();
      await new Promise<void>((resolve) => setTimeout(resolve, 300));
    } finally {
      this.isRefreshing = false;
    }
  }

  private async loadAllData(): Promise<void> {
    if (!this.tokens) {
      return;
    }

    this.isLoading = true;
    this.tasksByPlan = [];
    this.medicalRecords = [];

    try {
      // 并行加载基础数据
      const results = await Promise.all([
        this.api.fetchDevices(),
        this.api.fetchFeedingPlans(),
        this.api.fetchAlerts(),
        this.api.fetchPets(),
        this.api.fetchNotificationPreferences()
      ]);
      const devices: DeviceSummary[] = results[0] as DeviceSummary[];
      const plans: FeedingPlanSummary[] = results[1] as FeedingPlanSummary[];
      const alerts: AlertItem[] = results[2] as AlertItem[];
      const pets: PetProfile[] = results[3] as PetProfile[];
      const preferences: NotificationPreference[] = results[4] as NotificationPreference[];
      this.devices = devices;
      this.plans = plans;
      this.alerts = alerts;
      this.pets = pets;
      this.preferences = preferences;

      // 加载计划任务
      await this.loadTasksForPlans(this.plans);

      // 加载宠物相关数据
      if (this.pets.length > 0) {
        this.selectedPetId = this.pets[0].id;
        await this.loadMetricsForPet(this.selectedPetId);
      } else {
        this.selectedPetId = -1;
        this.clearMetrics();
        this.medicalRecords = [];
      }

      this.statusMessage = '';
    } catch (error) {
      let errorMessage = '加载数据失败';
      if (error instanceof Error) {
        if (error.message.includes('HTTP 401')) {
          errorMessage = '登录已过期，请重新登录';
          this.tokens = undefined;
        } else if (error.message.includes('HTTP')) {
          errorMessage = '服务器错误，请稍后重试';
        } else {
          errorMessage = '网络连接失败，请检查网络设置';
        }
      }
      this.statusMessage = errorMessage;
    } finally {
      this.isLoading = false;
    }
  }



  private async loadMetricsForPet(petId: number): Promise<void> {

    this.medicalRecords = [];

    try {

      this.weightMetrics = await this.api.fetchMetrics(petId, 'weight', '30d');

      this.intakeMetrics = await this.api.fetchMetrics(petId, 'intake', '7d');

      this.activityMetrics = await this.api.fetchMetrics(petId, 'activity', '7d');

    } catch (error) {

      this.statusMessage = '加载指标失败：' + String(error);

    }

    await this.loadMedicalRecords(petId);

  }



  private async feedDevice(deviceId: number): Promise<void> {
    this.feedingDeviceId = deviceId;
    try {
      await this.api.sendFeedCommand(deviceId, 20);
      this.statusMessage = '已发送投喂指令';
    } catch (error) {
      let errorMessage = '投喂失败';
      if (error instanceof Error) {
        if (error.message.includes('HTTP 401')) {
          errorMessage = '登录已过期，请重新登录';
          this.tokens = undefined;
        } else if (error.message.includes('HTTP 404')) {
          errorMessage = '设备不存在或离线';
        } else if (error.message.includes('HTTP')) {
          errorMessage = '服务器错误，请稍后重试';
        } else {
          errorMessage = '网络连接失败';
        }
      }
      this.statusMessage = errorMessage;
    } finally {
      this.feedingDeviceId = -1;
    }
  }



  private async simulatePlan(planId: number): Promise<void> {
    this.simulatingPlanId = planId;
    try {
      this.simulatedSlots = await this.api.simulatePlan(planId);
      this.statusMessage = '模拟完成';
    } catch (error) {
      let errorMessage = '模拟失败';
      if (error instanceof Error) {
        if (error.message.includes('HTTP 401')) {
          errorMessage = '登录已过期，请重新登录';
          this.tokens = undefined;
        } else if (error.message.includes('HTTP 404')) {
          errorMessage = '计划不存在';
        } else if (error.message.includes('HTTP')) {
          errorMessage = '服务器错误，请稍后重试';
        } else {
          errorMessage = '网络连接失败';
        }
      }
      this.statusMessage = errorMessage;
    } finally {
      this.simulatingPlanId = -1;
    }
  }

  private async loadTasksForPlans(plans: FeedingPlanSummary[]): Promise<void> {
    const aggregated: PlanTaskGroup[] = [];
    for (let index = 0; index < plans.length; index++) {
      const plan = plans[index];
      try {
        aggregated.push({ planId: plan.id, tasks: await this.api.fetchFeedingTasks(plan.id) });
      } catch (error) {
        aggregated.push({ planId: plan.id, tasks: [] });
        this.statusMessage = '加载喂食任务失败：' + String(error);
      }
    }
    this.tasksByPlan = aggregated;
  }

  private tasksForPlan(planId: number): FeedingTask[] {
    for (let index = 0; index < this.tasksByPlan.length; index++) {
      const entry = this.tasksByPlan[index];
      if (entry.planId === planId) {
        return entry.tasks;
      }
    }
    return [];
  }

  private async loadMedicalRecords(petId: number): Promise<void> {
    try {
      this.medicalRecords = await this.api.fetchMedicalRecords(petId);
    } catch (error) {
      this.medicalRecords = [];
      this.statusMessage = '加载医疗记录失败：' + String(error);
    }
  }

  private slotLabel(slot: FeedingSlot): string {
    const timeLabel = slot.time && slot.time.length > 0 ? slot.time : '未定时';
    if (slot.weekday !== undefined && slot.weekday !== null) {
      return this.weekdayLabel(slot.weekday) + ' ' + timeLabel;
    }
    return timeLabel;
  }

  private slotGramsLabel(slot: FeedingSlot): string {
    if (slot.grams === undefined || slot.grams === null) {
      return '未填充';
    }
    return String(slot.grams) + ' 克';
  }

  private slotTypeLabel(slot: FeedingSlot): string {
    if (!slot.type || slot.type.length === 0) {
      return '无類型';
    }
    return this.beautifyKey(slot.type);
  }

  private planGramLabel(grams?: number): string {
    if (grams === undefined || grams === null) {
      return '未填充';
    }
    return String(grams) + ' 克';
  }


  private switchView(viewId: number): void {
    const previous: number = this.activeView;
    this.activeView = viewId;
    if (viewId !== VIEW_FEEDING) {
      this.simulatedSlots = [];
    }
    if (previous === VIEW_FEEDING && viewId !== VIEW_FEEDING) {
      this.simulatedSlots = [];
    }
  }

  private hasPlanSlots(slots: FeedingSlot[] | undefined): boolean {
    if (!slots || slots.length === 0) {
      return false;
    }
    for (let index = 0; index < slots.length; index++) {
      if (slots[index]) {
        return true;
      }
    }
    return false;
  }

  private normalizeSlots(source?: FeedingSlot[]): FeedingSlot[] {
    if (!source || source.length === 0) {
      return [];
    }
    const sanitized: FeedingSlot[] = [];
    for (let index = 0; index < source.length; index++) {
      const raw = source[index];
      if (!raw) {
        continue;
      }
      const normalized: FeedingSlot = {
        time: raw.time ? raw.time : '',
        grams: raw.grams !== undefined && raw.grams !== null ? raw.grams : 0,
        type: raw.type ? raw.type : '',
      };
      if (raw.weekday !== undefined && raw.weekday !== null) {
        normalized.weekday = raw.weekday;
      }
      sanitized.push(normalized);
    }
    return sanitized;
  }

  private async getPreferenceStore(): Promise<preferences.Preferences | undefined> {
    if (this.preferenceStore) {
      return this.preferenceStore;
    }
    const context = GlobalContext.getContext();
    if (!context) {
      return undefined;
    }
    try {
      this.preferenceStore = await preferences.getPreferences(context, PREF_FILE);
    } catch (error) {
      this.statusMessage = '无法初始化本地设置';
      return undefined;
    }
    return this.preferenceStore;
  }

  private async persistSession(tokens: TokenPair): Promise<void> {
    try {
      const store = await this.getPreferenceStore();
      if (!store) {
        return;
      }
      await store.put(PREF_KEY_ACCESS, tokens.accessToken);
      await store.put(PREF_KEY_REFRESH, tokens.refreshToken);
      await store.put(PREF_KEY_EXPIRES, tokens.expiresIn);
      await store.put(PREF_KEY_USERNAME, this.username);
      await store.flush();
    } catch (error) {
      console.error('保存会话失败:', error);
      // 不显示错误消息，因为这不影响核心功能
    }
  }

  private async persistBaseUrl(): Promise<void> {
    try {
      const store = await this.getPreferenceStore();
      if (!store) {
        return;
      }
      await store.put(PREF_KEY_BASE_URL, this.apiBaseUrl);
      await store.flush();
    } catch (error) {
      console.error('保存API地址失败:', error);
      // 不显示错误消息，因为这不影响核心功能
    }
  }

  private async clearSessionStorage(): Promise<void> {
    try {
      const store = await this.getPreferenceStore();
      if (!store) {
        return;
      }
      await store.delete(PREF_KEY_ACCESS);
      await store.delete(PREF_KEY_REFRESH);
      await store.delete(PREF_KEY_EXPIRES);
      await store.flush();
    } catch (error) {
      console.error('清除会话存储失败:', error);
      // 不显示错误消息，因为这不影响核心功能
    }
  }

  private async restoreSession(): Promise<void> {
    try {
      const store = await this.getPreferenceStore();
      if (!store) {
        return;
      }
      const savedBaseUrl: string = (await store.get(PREF_KEY_BASE_URL, '')) as string;
      if (savedBaseUrl.length > 0) {
        this.apiBaseUrl = savedBaseUrl;
        this.api.setBaseUrl(savedBaseUrl);
      }
      const savedUser: string = (await store.get(PREF_KEY_USERNAME, '')) as string;
      if (savedUser.length > 0) {
        this.username = savedUser;
      }
      const accessToken: string = (await store.get(PREF_KEY_ACCESS, '')) as string;
      const refreshToken: string = (await store.get(PREF_KEY_REFRESH, '')) as string;
      const expiresValue: number = (await store.get(PREF_KEY_EXPIRES, 0)) as number;
      if (accessToken.length > 0 && refreshToken.length > 0) {
        const expiresIn: number = expiresValue > 0 ? expiresValue : 0;
        const restored: TokenPair = {
          accessToken,
          refreshToken,
          expiresIn,
        };
        this.tokens = restored;
        this.api.setToken(accessToken);
        await this.loadAllData();
        this.statusMessage = '';
      }
    } catch (error) {
      console.error('恢复会话失败:', error);
      this.statusMessage = '恢复登录状态失败，请重新登录';
      // 清除可能损坏的数据
      await this.clearSessionStorage();
    }
  }

  private weekdayLabel(weekday: number): string {
    const labels: string[] = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    if (weekday >= 0 && weekday < labels.length) {
      return labels[weekday];
    }
    return '日';
  }

  private isSelectedPet(petId: number): boolean {
    return this.selectedPetId === petId;
  }

  private formatDateTime(value: string | undefined): string {
    if (!value || value.length === 0) {
      return '未知';
    }
    const parts = value.split('.');
    const base = parts.length > 0 ? parts[0] : value;
    return base.replace('T', ' ');
  }

  private capitalize(value: string): string {
    if (!value || value.length === 0) {
      return '';
    }
    return value.charAt(0).toUpperCase() + value.slice(1).toLowerCase();
  }

  private toneForTaskStatus(status: string): ToneStyle {
    const normalized = status ? status.toLowerCase() : '';
    if (normalized === 'success' || normalized === 'completed') {
      return this.tonePositive();
    }
    if (normalized === 'failed' || normalized === 'error') {
      return this.toneDanger();
    }
    if (normalized === 'dispatched' || normalized === 'in_progress') {
      return this.toneWarning();
    }
    return this.toneInfo();
  }

  private toneForRecordStatus(status: string): ToneStyle {
    const normalized = status ? status.toLowerCase() : '';
    if (normalized === 'completed' || normalized === 'closed') {
      return this.tonePositive();
    }
    if (normalized === 'scheduled' || normalized === 'pending') {
      return this.toneInfo();
    }
    if (normalized === 'cancelled' || normalized === 'overdue' || normalized === 'missed') {
      return this.toneDanger();
    }
    return this.toneWarning();
  }



  private async togglePreference(prefId: number): Promise<void> {

    let target: NotificationPreference | null = null;

    const updated: NotificationPreference[] = [];

    for (let index = 0; index < this.preferences.length; index++) {

      const current = this.preferences[index];

      if (current.id === prefId) {

        const toggled: NotificationPreference = {

          id: current.id,

          channel: current.channel,

          quietHours: current.quietHours,

          enabled: !current.enabled,

        };

        target = toggled;

        updated.push(toggled);

      } else {

        updated.push({

          id: current.id,

          channel: current.channel,

          quietHours: current.quietHours,

          enabled: current.enabled,

        });

      }

    }

    if (!target) {
      this.statusMessage = '未找到通知偏好';
      return;
    }

    const preference: NotificationPreference = {
      id: target.id,
      channel: target.channel,
      quietHours: target.quietHours,
      enabled: target.enabled,
    };

    try {

      await this.api.updateNotificationPreference(preference);

      this.preferences = updated;

      this.statusMessage = '已更新通知偏好';

  } catch (error) {

      this.statusMessage = '更新失败：' + String(error);

    }

  }



  private async selectPet(petId: number): Promise<void> {

    if (this.selectedPetId === petId) {


    }

    this.selectedPetId = petId;

    await this.loadMetricsForPet(petId);

  }



  private async logout(): Promise<void> {
    try {
      // 尝试调用后端注销API
      await this.api.logout();
    } catch (error) {
      // 即使后端注销失败，也要清理本地状态
      console.warn('Backend logout failed:', error);
    }

    // 清理本地状态
    await this.clearSessionStorage();
    this.tokens = undefined;
    this.api.clearToken();

    // 重置所有数据
    this.devices = [];
    this.plans = [];
    this.alerts = [];
    this.pets = [];
    this.preferences = [];
    this.tasksByPlan = [];
    this.medicalRecords = [];
    this.simulatedSlots = [];
    this.clearMetrics();

    // 重置UI状态
    this.activeView = VIEW_DASHBOARD;
    this.selectedPetId = -1;
    this.statusMessage = '已退出登录';
  }



  private clearMetrics(): void {

    this.weightMetrics = [];

    this.intakeMetrics = [];

    this.activityMetrics = [];

    this.medicalRecords = [];

    this.tasksByPlan = [];

  }



  private recentMetrics(source: MetricPoint[]): MetricPoint[] {

    const result: MetricPoint[] = [];

    const total: number = source.length;

    const start: number = total > 5 ? total - 5 : 0;

    for (let index = start; index < total; index++) {

      result.push(source[index]);

    }

    return result;

  }

}

