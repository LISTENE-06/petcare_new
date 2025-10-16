# 智能宠物喂养与健康助手｜PRD 模块清单

>
> 范围：客户端（北向应用）与 Server（云端/后端）  
> 目标：支撑智能喂食、健康数据管理、宠物档案、通知与知识库等核心业务；首版满足单设备/多宠管理、计划投喂、异常预警与数据可视化。

---

## 目录
- A. 客户端（App）模块清单  
- B. Server（后端｜FastAPI + SQLite）模块清单  
- C. 跨端与接口规范  
- D. 指标、权限与合规

---

## A. 客户端（App）模块清单

### APP-01 账号与身份
- **目标**：统一登录、设备与宠物数据多端同步
- **能力**：手机号/邮箱登录、验证码/密码、注销、会话续期、退出登录
- **权限**：通知、蓝牙、相机、相册、定位（配网）
- **依赖**：SVC-01 身份与鉴权
- **优先级**：P0

### APP-02 首次配网与设备绑定
- **能力**：蓝牙/BLE 或 SoftAP 配网；扫码绑定（设备 SN/Qr）；失败回退
- **状态**：绑定/解绑、设备命名、位置/房间标签
- **依赖**：SVC-02 设备接入、SVC-03 指令下发
- **优先级**：P0

### APP-03 设备控制面板
- **能力**：
  - 立即投喂（克数、通道）；暂停/恢复；童锁
  - 模式切换：定时/定量/手动/智能
  - 状态与传感器：余粮、出粮电机、卡粮/仓盖、温湿度、摄像头（可选）
  - 告警展示与确认
- **依赖**：SVC-03 指令下发、SVC-05 设备影子
- **优先级**：P0

### APP-04 喂食计划与任务
- **能力**：新建/编辑/删除计划（按天/周循环、时点、每次克数、口粮类型、临时调整、跳餐规则）
- **记录**：按日/周/月统计，导出 CSV
- **依赖**：SVC-04 计划编排、SVC-06 事件与回执
- **优先级**：P0

### APP-05 健康数据与趋势
- **能力**：体重、进食量、活动量（可选饮水）曲线（D/W/M）、阈值对比、同品种参考
- **异常**：体重快速增减、食量骤变、活动骤降/夜间异常活跃
- **用户标注**：发情、绝育、用药、外出等
- **依赖**：SVC-07 健康数据存储、SVC-08 规则/预警
- **优先级**：P0

### APP-06 宠物档案
- **能力**：基本信息（姓名/种类/品种/性别/生日/绝育/芯片）、照片、过敏/禁食
- **医疗**：疫苗计划、驱虫、就诊记录、处方、到期提醒
- **多宠**：卡片切换、设备绑定关系
- **依赖**：SVC-09 宠物与医疗记录
- **优先级**：P0

### APP-07 消息与通知中心
- **能力**：推送订阅（投喂完成/失败、缺粮、卡粮、温湿度越界、健康预警、固件升级）
- **控制**：频控、静默时段、自定义阈值
- **依赖**：SVC-10 通知中心
- **优先级**：P0

### APP-08 多媒体与相册（可选）
- **能力**：实时预览、事件录像、拍照与剪辑、云相册
- **依赖**：SVC-11 媒体存储、SVC-12 短期签名 URL
- **优先级**：P2

### APP-09 知识库与推荐（可选）
- **能力**：按品种/年龄/季节/症状搜索与浏览；相关推荐
- **依赖**：SVC-13 CMS/知识库
- **优先级**：P2

### APP-10 设置与反馈
- **能力**：单位/语言、日志上报、一键反馈（带诊断信息）、关于/隐私
- **依赖**：SVC-14 反馈与日志
- **优先级**：P1

---

## B. Server（后端｜FastAPI + SQLite）模块清单

> **技术栈**：FastAPI（uvicorn）、SQLite（SQLAlchemy/SQLModel）、Pydantic、Alembic（可选迁移）、
> Redis（可选缓存/队列）、MQTT Broker（EMQX/Mosquitto，外部服务）。

### SVC-01 身份与鉴权
- **接口**：OAuth2 Password / Authorization Code（移动端），JWT，Token 刷新
- **设备认证**：SN 绑定 + 设备密钥；设备→云采用 TLS；可选设备证书
- **实现**：FastAPI 路由 + 依赖注入；SQLite 存储用户/会话；密码哈希（argon2/bcrypt）

### SVC-02 设备接入（MQTT/HTTP 网关）
- **能力**：设备注册、激活、心跳保活、在线状态、固件信息
- **协议**：MQTT 主题：`devices/{id}/event`、`devices/{id}/state`、`devices/{id}/cmd`
- **实现**：MQTT 客户端（后端）消费事件→落库（SQLite）；HTTP 回调兜底

### SVC-03 指令下发
- **指令**：投喂、模式切换、校准、固件升级、摄像头控制
- **幂等**：`command_id` 去重；超时/重试；回执匹配
- **实现**：FastAPI POST → 生成指令→发布 MQTT → 等待回执 → 持久化

### SVC-04 计划编排与调度
- **能力**：根据用户设置生成定时任务；时区与夏令时；失败重试；冲突检测
- **实现**：APScheduler/Cron 触发器 + SQLite 任务表；任务队列（可选 Redis）

### SVC-05 设备影子（Digital Twin）
- **模型**：期望态/报告态；字段示例：`desired.mode`、`reported.levels.grain`
- **实现**：影子表（SQLite）+ ETag/版本号；拉取/合并/审计

### SVC-06 事件与回执流水
- **事件**：投喂开始/完成/失败、卡粮、缺粮、过流、仓盖异常、温湿度越界
- **实现**：事件表（SQLite，按时间索引）；查询分页；导出 CSV

### SVC-07 健康数据存储（时序 in SQLite）
- **指标**：体重、进食量、活动量、饮水量、环境温湿度、余粮重量
- **实现**：**窄表**（metric, value, ts）或**宽表**（列式）两种方案择一；建立（metric, ts）复合索引；
  - 近 12 个月为热数据；聚合视图（日/周/月）物化（定时刷新）

### SVC-08 规则引擎与预警
- **规则**：阈值、滑动窗口、分位数、季节性；用户自定义阈值
- **动作**：推送通知、Webhook（可选）、告警抑制与合并
- **实现**：规则表 + 规则执行器（异步任务）

### SVC-09 宠物与医疗记录（关系型）
- **实体**：User、Family、Device、Pet、MedicalRecord、Vaccination、Allergy、Diet
- **实现**：标准 CRUD；到期提醒（APScheduler 定时扫描）

### SVC-10 通知中心
- **通道**：移动端推送（iOS/Android/华为）
- **偏好**：用户阈值、静默时段、语言模板
- **实现**：模板表 + 发送记录表；频控与去抖

### SVC-11 媒体存储
- **方案 A（首版）**：对象存储对接（推荐），仅在 SQLite 存索引/元数据
- **方案 B（简化）**：本地文件系统（开发环境），SQLite 管理引用

### SVC-12 媒体访问签名
- **能力**：短期签名 URL、鉴权、带宽限速（依赖对象存储能力）

### SVC-13 CMS/知识库（可选）
- **能力**：文章管理、标签分类、发布/下线、全文检索（SQLite FTS5）

### SVC-14 反馈与日志
- **能力**：应用反馈单、设备/网络/崩溃日志上报、工单闭环
- **实现**：表结构 + 附件引用；后台审核流（简单状态机）

### SVC-15 可观测性与审计
- **监控**：在线设备、消息延迟、投喂成功率、异常率（应用指标暴露 `/metrics`）
- **日志**：结构化日志（JSON）；Trace ID；审计日志（谁在何时做了什么）

### SVC-16 配置与固件管理（FOTA）
- **能力**：固件包管理、分批灰度、回滚、设备分组
- **实现**：固件表 + 分发策略；下载链接签名

### SVC-17 安全与合规
- **数据**：传输/存储加密（传输层 TLS；敏感字段加密存储）；数据导出/删除
- **风控**：登录/绑定异常检测、限流/防刷（FastAPI 中间件）

> **容量与局限**（基于 SQLite）：
> - 单机存储、并发写入能力有限；建议读多写少场景优先，热点写入通过批量落库/异步队列缓冲。
> - 若设备规模或数据量增长，可平滑迁移至 PostgreSQL/TSDB，保持 ORM/DAO 层抽象以便演进。

---

## C. 跨端与接口规范

### C-01 API 形态（FastAPI）
- **外部**：REST（管理/查询）、WebSocket（通知）
- **设备通道**：MQTT（命题要求）
- **版本**：`/api/v1`；错误码规范、幂等键（Idempotency-Key）

### C-02 关键接口（示例）
- `POST /auth/login`、`POST /auth/refresh`
- `POST /devices/bind`、`GET /devices/{id}`、`GET /devices/{id}/shadow`
- `POST /devices/{id}/commands/feed { grams, channel }`
- `POST /feeding-plans`、`GET /pets/{id}/feeding-plans`
- `GET /pets/{id}/metrics?type=weight|intake|activity&range=7d`
- `GET /alerts?deviceId=&from=&to=`、`POST /alerts/{id}/ack`
- `GET/PUT /pets/{id}`、`POST /pets/{id}/medical-records`
- `POST /notify/register-device-token`、`GET /media/signed-url?key=`

### C-03 数据模型（核心｜SQLite）
- **FeedingPlan**：`id, petId, deviceId, cron/slots[], grams, type, enabled`
- **FeedingTask/Run**：`id, planId, scheduleAt, status, result, ackAt`
- **SensorReading**：`id, deviceId, metric, value, ts`
- **Alert**：`id, type, level, deviceId/petId, threshold, status, ts`
- **Pet**：`id, profile{species, breed, sex, dob, neutered}, allergies[]`

---

## D. 指标、权限与合规

### D-01 体验指标（App）
- 首屏可交互 < 2s；图表渲染 < 300ms（命中缓存）
- 配网成功率 ≥ 95%；设备控制端到端延迟 P95 ≤ 3s

### D-02 稳定性（Server｜FastAPI + SQLite）
- 核心 API 可用性 ≥ 99.9%（单实例高可用可通过主备）；
- 指令成功率 ≥ 99%；计划准点执行率 ≥ 99.5%

### D-03 安全与隐私
- TLS1.2+；对象存储私有桶 + 临时签名
- 用户数据可导出/可删除；日志与访问审计全覆盖

---

> 备注：该清单为“无时间线”的结构化需求蓝图，可继续拆解为《详细 PRD》《API Swagger 草案（FastAPI OpenAPI 自动化生成）》与《ER 图（SQLite）》等交付件。

