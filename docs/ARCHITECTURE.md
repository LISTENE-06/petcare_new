# 智能宠物喂养与健康助手｜系统架构设计

本文档在《docs/PRD.md》基础上，梳理首版需要落地的核心功能、数据模型、接口分工与运行时协同关系，指导客户端与后端的开发实现。

## 1. 总览

- **前端（HarmonyOS 北向应用）**：以 ArkTS 构建多页面应用，覆盖登录、设备仪表盘、喂食计划、健康趋势、宠物档案和通知中心等核心场景。
- **后端（FastAPI + SQLite）**：提供 OAuth2/JWT 认证、设备绑定与影子管理、投喂计划调度、事件与健康数据存储、规则告警、宠物档案以及通知偏好管理等服务。
- **消息与调度**：使用 APScheduler 实现计划投喂与提醒任务，队列/事件流使用内存通道模拟（可平滑替换为 Redis/MQTT）。
- **设备互动**：后端维护设备影子（期望/上报状态）和指令队列，客户端通过 REST/WebSocket 进行查询与控制。

## 2. 数据模型

| 模型 | 关键字段 | 说明 |
| ---- | -------- | ---- |
| `User` | `id`, `email`, `phone`, `hashed_password`, `is_active`, `created_at` | 账号体系，支持邮箱/手机号登录。 |
| `SessionToken` | `id`, `user_id`, `token`, `expires_at`, `created_at` | 刷新 Token 存储，用于会话续期。 |
| `Device` | `id`, `sn`, `name`, `room`, `status`, `last_seen`, `owner_id` | 智能喂食器设备，支持房间标签、在线状态。 |
| `DeviceShadow` | `id`, `device_id`, `desired`, `reported`, `version`, `updated_at` | JSON 字段保存设备期望/上报态及版本。 |
| `Pet` | `id`, `name`, `species`, `breed`, `sex`, `dob`, `neutered`, `avatar`, `owner_id` | 宠物档案。 |
| `PetDevice` | `id`, `pet_id`, `device_id`, `is_primary` | 宠物与设备关系表。 |
| `MedicalRecord` | `id`, `pet_id`, `type`, `title`, `description`, `scheduled_at`, `status` | 疫苗、驱虫、就诊等记录。 |
| `FeedingPlan` | `id`, `pet_id`, `device_id`, `plan_name`, `cron_expr`, `slots`, `grams`, `feed_type`, `enabled` | 喂食计划配置，支持周循环时段与克数。 |
| `FeedingTask` | `id`, `plan_id`, `scheduled_at`, `status`, `result`, `command_id`, `executed_at` | 计划实例任务，关联指令回执。 |
| `Command` | `id`, `device_id`, `type`, `payload`, `status`, `acknowledged_at`, `sent_at` | 指令下发与回执管理。 |
| `SensorReading` | `id`, `device_id`, `metric`, `value`, `recorded_at` | 设备及宠物健康指标（体重、食量、活动量等）。 |
| `Alert` | `id`, `device_id`, `pet_id`, `alert_type`, `level`, `message`, `status`, `triggered_at`, `acknowledged_at` | 告警记录，支持确认。 |
| `Rule` | `id`, `name`, `scope`, `config`, `enabled`, `created_at` | 规则引擎配置，包含阈值、滑动窗口等参数。 |
| `NotificationPreference` | `id`, `user_id`, `channel`, `quiet_hours`, `thresholds`, `enabled` | 通知偏好与静默时段。 |
| `DeviceToken` | `id`, `user_id`, `platform`, `token`, `last_registered_at` | 推送通道令牌。 |

> 说明：JSON 字段均使用 `JSON` 类型（SQLite 中 Text + 序列化）存储，读取时通过 Pydantic 模型约束结构。

## 3. API 模块划分

- **Auth (`/api/v1/auth`)**
  - `POST /login`：邮箱/手机号 + 密码登录，返回访问 Token 与刷新 Token。
  - `POST /refresh`：刷新访问 Token。
  - `POST /logout`：注销刷新 Token。
- **Devices (`/api/v1/devices`)**
  - `POST /bind`：SN + 验证码绑定设备。
  - `GET /`：列出当前用户设备及在线状态。
  - `GET /{device_id}/shadow`：获取设备影子。
  - `PUT /{device_id}/shadow`：更新期望态。
  - `POST /{device_id}/commands/feed`：立即投喂。
  - `POST /{device_id}/commands`：通用指令下发（模式切换、校准等）。
  - `GET /{device_id}/commands`：查询指令状态。
- **Feeding Plans (`/api/v1/feeding-plans`)**
  - CRUD 接口 + `POST /{plan_id}/simulate` 模拟。
- **Health Metrics (`/api/v1/metrics`)**
  - `POST /bulk`：批量上传采集数据。
  - `GET /pets/{pet_id}`：查询指定指标时间序列。
- **Alerts (`/api/v1/alerts`)**
  - 列表、确认、统计。
- **Pets (`/api/v1/pets`)**
  - 宠物档案 CRUD，医疗记录子资源。
- **Notifications (`/api/v1/notifications`)**
  - 通知偏好、静默时段、设备 Token 注册。

WebSocket `/api/v1/stream/alerts` 将实时推送告警与指令回执（开发阶段使用内存广播）。

## 4. 关键后端组件

- **认证模块**：基于 OAuth2 Password Flow，使用 `fastapi.security.OAuth2PasswordBearer` + `passlib` 进行密码哈希，JWT 采用 `python-jose`。
- **指令总线**：统一的 `CommandService` 生成指令记录，写入内存队列模拟 MQTT 发布，设置超时重试（轮询任务）。
- **APScheduler 调度器**：
  - 周期性扫描喂食计划生成未来 24 小时任务。
  - 执行到期任务 -> 生成投喂指令 -> 等待回执 -> 更新任务状态。
  - 扫描医疗记录/疫苗到期生成提醒。
- **规则引擎**：简化实现，基于 Pandas 风格聚合改为 Python 逻辑：
  - 支持阈值、百分比变化、夜间活动检测。
  - 命中规则生成 `Alert` 并通过通知模块触发推送。
- **通知模块**：提供 `notify_event` 方法模拟推送（打印日志 + 写入发送记录），后续可替换平台 SDK。

## 5. HarmonyOS 前端信息架构

- 使用 `@ohos/stateMgmt` 的 `AppStorage` 管理全局会话、设备列表、宠物列表等状态。
- **页面与路由**
  - `pages/LoginPage.ets`
  - `pages/DashboardPage.ets`（设备摘要、告警）
  - `pages/DeviceDetailPage.ets`
  - `pages/FeedingPlanPage.ets`
  - `pages/HealthTrendsPage.ets`
  - `pages/PetProfilePage.ets`
  - `pages/NotificationsPage.ets`
  - `pages/SettingsPage.ets`（基础配置）
- **公共组件**
  - `components/MetricChart.ets`
  - `components/AlertBadge.ets`
  - `components/PlanCard.ets`
- **数据访问层**
  - `common/api/ApiClient.ets` 负责 Token、请求封装。
  - `common/api/modules/*.ets` 对应后端模块。

## 6. 测试策略

- 后端使用 `pytest` + `httpx.AsyncClient` 进行接口测试，覆盖认证、设备绑定、计划调度、告警规则等核心流。
- 前端提供 `mock/` 数据与 `Feature Preview` 页用于联调前验证 UI。

## 7. 运行方式

1. `cd server && pip install -r requirements.txt`
2. `uvicorn app.main:app --reload`
3. HarmonyOS 侧通过 DevEco Studio 或命令行构建运行，`ApiClient` 默认指向 `http://127.0.0.1:8000/api/v1`。

## 8. 演进建议

- 将内存队列迁移为 Redis Stream / MQTT Broker。
- 健康数据存储热点拆分为时序数据库（例如 TimescaleDB）。
- 引入独立规则编排 UI 与可视化调试。
- 完善 WebSocket 与推送服务对接华为/苹果生态。

