import { MainViewModel } from '../viewmodels/MainViewModel';
import { AppState } from '../models/AppState';
import { UIHelpers } from '../models/UIHelpers';
import { DeviceSummary, FeedingPlanSummary, AlertItem } from '../common/api/ApiTypes';
// 首帧提取与图像模糊相关 API（按 HarmonyOS NEXT 对应导入）
import avmetadata from '@ohos.multimedia.avmetadata';
import image from '@ohos.multimedia.image';
import resourceManager from '@ohos.resourceManager';
import { uiEffect } from '@kit.ArkGraphics2D';

// 本地视频监控 Mock 类型（ArkTS 需使用显式 interface）
interface CameraMock {
  id: number;
  name: string;
  location: string;
  status: 'online' | 'offline';
  resolution: string;
  lastActive: string;
}

/**
 * 仪表盘视图组件
 */
@Component
export struct DashboardView {
  @Link viewModel: MainViewModel;
  @Link appState: AppState;

  // 视频监控 mock 数据与当前播放状态
  @State cameras: CameraMock[] = [
    { id: 1, name: '厨房摄像头', location: '厨房', status: 'online', resolution: '1080p', lastActive: '今天 10:02' } as CameraMock
  ];
  // ArkTS 要求 @State 指定默认值，使用 -1 表示未播放
  @State playingCameraId: number = -1;
  // 首帧缓存：key 为 cameraId，value 为 PixelMap（null 表示提取失败，未定义表示未提取）
  @State private firstFrameCache: { [cameraId: number]: image.PixelMap | null } = {};
  // 提取中的相机集合，避免重复提取
  private firstFrameLoading: Set<number> = new Set();

  // 视频控制器：用于在 onPrepared 后显式启动，提升兼容性
  private videoController: VideoController = new VideoController();

  // 返回监控视频的 Mock 资源
  // 说明：暂时使用公网 MP4 作为回退，避免本地缺少 mock.mp4 资源导致编译错误。
  // 后续将 mock.mov 转码为 MP4(H.264+AAC) 并放入 rawfile/ 后，可切换回本地资源。
  private getMockVideoSrc(): string | Resource {
    // 本地资源（待你添加 mock.mp4 到 rawfile/ 后启用）
    // return $rawfile('mock.mp4');
    // 公网示例资源（用于验证解码链路）：
    return 'https://www.w3schools.com/html/mov_bbb.mp4';
  }

  /**
   * 提取 rawfile/mock.mov 的首帧作为封面（PixelMap）
   * 说明：使用 rawfile 保证离线、稳定，避免网络视频源首帧拉取不确定性。
   */
  private async extractFirstFrameFor(camId: number): Promise<void> {
    if (this.firstFrameCache.hasOwnProperty(String(camId)) || this.firstFrameLoading.has(camId)) {
      return;
    }
    this.firstFrameLoading.add(camId);
    try {
      const ctx = getContext(this);
      const rm = ctx.resourceManager as resourceManager.ResourceManager;
      const fdInfo = await rm.getRawFileDescriptor('mock.mov');
      const helper = avmetadata.createAVMetadataHelper();
      // 设置资源来源（fd + offset + length）
      await helper.setSource(fdInfo.fd, fdInfo.offset, fdInfo.length);
      // 抓取 0us 位置的像素帧
      const pixelMap = await helper.fetchVideoPixelMapByTime(0);
      await helper.release();
      await rm.closeRawFileDescriptor(fdInfo);
      // 写入状态缓存
      this.firstFrameCache = { ...this.firstFrameCache, [camId]: pixelMap };
    } catch (err) {
      console.error('提取视频首帧失败:', JSON.stringify(err));
      this.firstFrameCache = { ...this.firstFrameCache, [camId]: null };
    } finally {
      this.firstFrameLoading.delete(camId);
    }
  }

  build() {
    Column({ space: 16 }) {
      // 概览卡片
      this.SummaryCard()
      // 设备状态卡片
      this.DeviceStatusCard()
      // 视频监控卡片（Mock）
      this.VideoMonitorCard()
      
      // 计划状态卡片
      this.PlanStatusCard()
      
      // 警告信息卡片
      this.AlertsCard()
      
      // 快速操作卡片
      this.QuickActionsCard()
    }
    .width('100%')
    .padding(16)
    
  }

  @Builder
  SummaryCard() {
    Column({ space: 8 }) {
      Row() {
        Text(this.appState.householdName || '我的家庭')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        Blank()

        Text(this.appState.lastSync ? `最后同步 ${this.appState.lastSync}` : '')
          .fontSize(12)
          .fontColor('#999999')
      }
      .width('100%')

      Row({ space: 16 }) {
        Column() {
          Text('在线设备')
            .fontSize(12)
            .fontColor('#666666')
          Text(String(this.appState.dashboardStats?.onlineDevices ?? this.appState.getOnlineDeviceCount()))
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .fontColor('#34C759')
        }
        .layoutWeight(1)

        Column() {
          Text('启用计划')
            .fontSize(12)
            .fontColor('#666666')
          Text(String(this.appState.dashboardStats?.enabledPlans ?? this.appState.getEnabledPlanCount()))
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .fontColor('#007AFF')
        }
        .layoutWeight(1)

        Column() {
          Text('今日投喂')
            .fontSize(12)
            .fontColor('#666666')
          Text(`${this.appState.dashboardStats?.todayFedGrams ?? 0} g`)
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
        }
        .layoutWeight(1)

        Column() {
          Text('下次喂食')
            .fontSize(12)
            .fontColor('#666666')
          Text(this.appState.dashboardStats?.nextFeedingTime ?? '-')
            .fontSize(20)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
        }
        .layoutWeight(1)
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({
      radius: 4,
      color: '#00000010',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder
  VideoMonitorCard() {
    Column({ space: 12 }) {
      Row() {
        Text('视频监控')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        
        Blank()
        
        Text(`在线: ${this.cameras.filter(c => c.status === 'online').length}`)
          .fontSize(14)
          .fontColor('#34C759')
      }
      .width('100%')

      if (this.cameras.length > 0) {
        ForEach(this.cameras, (cam: CameraMock) => {
          Column({ space: 8 }) {
            // 预览区域：播放中显示视频；未播放时显示首帧高斯模糊封面
            if (this.playingCameraId === cam.id) {
              Video({ src: this.getMockVideoSrc(), controller: this.videoController })
                .width('100%')
                .height(120)
                .borderRadius(8)
                .autoPlay(true)
                .controls(false)
                .muted(true)
                .loop(true)
                .onPrepared(() => {
                  try {
                    console.info('Video prepared: 即将开始播放');
                    this.videoController.start();
                  } catch (e) {
                    console.error('Video start 失败:', e);
                  }
                })
                .onError(() => {
                  console.error('Video 播放错误：可能为解码失败或资源不可用');
                })
            } else {
              // 触发一次（幂等）首帧提取
              this.extractFirstFrameFor(cam.id);
              if (this.firstFrameCache.hasOwnProperty(String(cam.id)) && this.firstFrameCache[cam.id] instanceof Object) {
                // 已有首帧：显示模糊封面
                Stack() {
                  Image(this.firstFrameCache[cam.id] as image.PixelMap)
                    .width('100%')
                    .height(120)
                    .borderRadius(8)
                    .objectFit(ImageFit.Cover)
                    // 应用高斯模糊（API 12+：uiEffect.createFilter().blur(radius)）
                    .compositingFilter(uiEffect.createFilter().blur(16))

                  // 半透明蒙层 + 基本信息
                  Column({ space: 4 }) {
                    Text(cam.name)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#FFFFFF')
                    Text(`${cam.location} · ${cam.resolution}`)
                      .fontSize(12)
                      .fontColor('#FFFFFFCC')
                    Text(cam.status === 'online' ? '在线' : '离线')
                      .fontSize(12)
                      .fontColor(cam.status === 'online' ? '#9BE39B' : '#DDDDDD')
                  }
                  .padding(12)
                  .width('100%')
                  .height(120)
                  .borderRadius(8)
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
                  .backgroundColor('#00000033')
                }
                .width('100%')
                .height(120)
                .borderRadius(8)
                .clip(true)
              } else {
                // 未提取到首帧或失败：回退到轻量文字卡
                Column() {
                  Text(cam.name)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#333333')
                  Text(`${cam.location} · ${cam.resolution}`)
                    .fontSize(12)
                    .fontColor('#666666')
                  Text(cam.status === 'online' ? '在线' : '离线')
                    .fontSize(12)
                    .fontColor(cam.status === 'online' ? '#34C759' : '#999999')
                }
                .width('100%')
                .height(120)
                .borderRadius(8)
                .backgroundColor('#F0F0F0')
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
              }
            }

            Row({ space: 12 }) {
              Text(`最近活动: ${cam.lastActive}`)
                .fontSize(12)
                .fontColor('#666666')
                .layoutWeight(1)
              
              Button(this.playingCameraId === cam.id ? '停止' : '播放')
                .fontSize(14)
                .fontColor('#FFFFFF')
                .backgroundColor(this.playingCameraId === cam.id ? '#FF3B30' : '#007AFF')
                .borderRadius(8)
                .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                .enabled(cam.status === 'online')
                .onClick(() => {
                  this.playingCameraId = this.playingCameraId === cam.id ? -1 : cam.id;
                })
            }
            .width('100%')

            if (this.playingCameraId === cam.id) {
              Text('播放中')
                .fontSize(12)
                .fontColor('#007AFF')
            }
          }
          .width('100%')
          .padding({ left: 8, right: 8, top: 8, bottom: 8 })
        })
      } else {
        Text('暂无摄像头数据')
          .fontSize(14)
          .fontColor('#999999')
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding(20)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({
      radius: 4,
      color: '#00000010',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder
  DeviceStatusCard() {
    Column({ space: 12 }) {
      Row() {
        Text('设备状态')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        
        Blank()
        
        Text(`在线: ${this.appState.getOnlineDeviceCount()}`)
          .fontSize(14)
          .fontColor('#34C759')
      }
      .width('100%')

      if (this.appState.devices.length > 0) {
        ForEach(this.appState.devices.slice(0, 3), (device: DeviceSummary) => {
          Row({ space: 12 }) {
            Circle({ width: 8, height: 8 })
              .fill(device.status === 'online' ? '#34C759' : '#FF3B30')
            
            Text(device.name)
              .fontSize(16)
              .fontColor('#333333')
              .layoutWeight(1)
            
            Text(UIHelpers.formatStatus(device.status))
              .fontSize(14)
              .fontColor(UIHelpers.getToneByStatus(device.status).text)
          }
          .width('100%')
          .padding({ left: 8, right: 8 })
        })
      } else {
        Text('暂无设备数据')
          .fontSize(14)
          .fontColor('#999999')
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding(20)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({
      radius: 4,
      color: '#00000010',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder
  PlanStatusCard() {
    Column({ space: 12 }) {
      Row() {
        Text('计划状态')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        
        Blank()
        
        Text(`启用: ${this.viewModel.appState.getEnabledPlanCount()}`)
          .fontSize(14)
          .fontColor('#007AFF')
      }
      .width('100%')

      if (this.appState.plans.length > 0) {
        ForEach(this.appState.plans.slice(0, 3), (plan: FeedingPlanSummary) => {
          Row({ space: 12 }) {
            Circle({ width: 8, height: 8 })
              .fill(plan.enabled ? '#007AFF' : '#CCCCCC')
            
            Text(plan.planName)
              .fontSize(16)
              .fontColor('#333333')
              .layoutWeight(1)
            
            Text(plan.enabled ? '启用' : '禁用')
              .fontSize(14)
              .fontColor(plan.enabled ? '#007AFF' : '#999999')
          }
          .width('100%')
          .padding({ left: 8, right: 8 })
        })
      } else {
        Text('暂无计划数据')
          .fontSize(14)
          .fontColor('#999999')
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding(20)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({
      radius: 4,
      color: '#00000010',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder
  AlertsCard() {
    Column({ space: 12 }) {
      Row() {
        Text('警告信息')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        
        Blank()
        
        if (this.appState.alerts.length > 0) {
          Text(`${this.appState.alerts.length} 条`)
            .fontSize(14)
            .fontColor('#FF3B30')
        }
      }
      .width('100%')

      if (this.appState.alerts.length > 0) {
        ForEach(this.appState.alerts.slice(0, 3), (alert: AlertItem) => {
          Row({ space: 12 }) {
            Circle({ width: 8, height: 8 })
              .fill(UIHelpers.getToneByAlertLevel(alert.level).text)
            
            Column({ space: 4 }) {
              Text(alert.message)
                .fontSize(16)
                .fontColor('#333333')
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              
              Text(UIHelpers.formatAlertLevel(alert.level))
                .fontSize(12)
                .fontColor(UIHelpers.getToneByAlertLevel(alert.level).text)
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
          .width('100%')
          .padding({ left: 8, right: 8 })
        })
      } else {
        Text('暂无警告信息')
          .fontSize(14)
          .fontColor('#999999')
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding(20)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({
      radius: 4,
      color: '#00000010',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder
  QuickActionsCard() {
    Column({ space: 12 }) {
      Text('快速操作')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      Row({ space: 12 }) {
        // 刷新数据按钮
        Button('刷新数据')
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor('#007AFF')
          .borderRadius(8)
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .enabled(!this.appState.isRefreshing)
          .onClick(() => {
            this.viewModel.handleRefresh();
          })
          .layoutWeight(1)

        // 投喂所有设备按钮
        Button('投喂所有')
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor('#34C759')
          .borderRadius(8)
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .enabled(this.appState.devices.length > 0)
          .onClick(() => {
            this.feedAllDevices();
          })
          .layoutWeight(1)
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({
      radius: 4,
      color: '#00000010',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 投喂所有设备
   */
  private async feedAllDevices(): Promise<void> {
    for (const device of this.viewModel.appState.devices) {
      if (device.status === 'online') {
        await this.viewModel.feedDevice(device.id);
      }
    }
  }
}