# PetCare 开发指南

## 后端：FastAPI + SQLite
1. 准备环境：Python 3.11 或更高版本。
2. 安装依赖
   ```bash
   cd server
   pip install -r requirements.txt
   ```
3. 启动服务
   ```bash
   uvicorn app.main:app --reload --host 0.0.0.0
   ```
   - 默认监听 `http://127.0.0.1:8000`
   - 首次启动会初始化 SQLite 数据库，并写入演示账号：邮箱 `demo@petcare.test`，密码 `ChangeMe!123`
4. 后台任务：应用启动后会载入 APScheduler，默认每 15 分钟生成未来喂食任务、每 1 分钟派发到期任务、每 30 分钟执行健康规则评估，可在 `server/app/tasks/scheduler.py` 调整周期。
5. 首次启动会自动写入一组演示数据（2 只宠物、2 台投喂器、喂食计划、传感器读数、通知偏好与示例告警等），方便前端直接浏览完整业务流程；如需禁用可在 `server/app/core/config.py` 中将 `seed_demo_data` 设置为 `False`。
6. 运行测试
   ```bash
   cd server
   pytest
   ```
   > 如果未安装 `pytest`，请重新执行 `pip install -r requirements.txt`

## 客户端：HarmonyOS ArkTS
1. 在 DevEco Studio 中通过 `Open Project` 导入 `PetCare` 工程。
2. 确保模拟器或真机与后端处于同一网络，API 地址可在设置页修改为 `http://<server-host>:8000/api/v1`。
3. 首次启动进入登录页，默认账号同上；主要页面包含：
   - 仪表盘：展示设备状态、最近投喂记录与告警摘要。
   - 喂食计划：计划卡片与 24 小时模拟预览，支持启停与编辑。
   - 健康数据：体重 / 饮食 / 活动曲线，支持切换时间范围。
   - 宠物档案：基本信息卡片与医疗、饮食标签。
   - 通知中心：查看推送记录并配置静默时段。
   - 设置：API 地址、主题模式、退出登录、预置数据重置。
4. 页面数据交互统一通过 `entry/src/main/ets/common/api/ApiClient.ets` 封装的 REST 模块，状态集中在 `AppStore` 中管理。

## 目录结构
- `docs/ARCHITECTURE.md`：系统架构、模块关系与接口分工。
- `server/app`：FastAPI 业务代码（API、模型、服务、任务）。
- `server/tests`：接口及业务回归测试。
- `entry/src/main/ets/common`：前端状态管理与 API 封装。
- `entry/src/main/ets/pages`：ArkTS 页面与 UI 实现。

## 后续扩展建议
- 引入 MQTT / Redis 替换内存通道，实现设备实时状态同步。
- 补充喂食计划与健康数据的可视化报表与历史统计。
- 打通推送渠道，集成厂商 SDK 提升高频告警送达率。
- 完善前后端部署脚本与配置，支持多环境（dev / stg / prod）切换。
