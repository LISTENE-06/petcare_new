import { MainViewModel } from '../viewmodels/MainViewModel';
import { UIHelpers } from '../models/UIHelpers';
import { DeviceSummary, FeedingPlanSummary } from '../common/api/ApiTypes';

/**
 * 投喂视图组件
 */
@Component
export struct FeedingView {
  @Link viewModel: MainViewModel;

  build() {
    Scroll() {
      Column({ space: 16 }) {
        // 设备列表
        this.DeviceListCard()
        
        // 计划列表
        this.PlanListCard()
        
        // 模拟结果
        if (this.viewModel.appState.simulatedSlots.length > 0) {
          this.SimulationResultCard()
        }
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  DeviceListCard() {
    Column({ space: 12 }) {
      Text('设备投喂')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      if (this.viewModel.appState.devices.length > 0) {
        ForEach(this.viewModel.appState.devices, (device: DeviceSummary) => {
          Row({ space: 12 }) {
            Column({ space: 4 }) {
              Text(device.name)
                .fontSize(16)
                .fontColor('#333333')
                .fontWeight(FontWeight.Medium)
              
              Text(UIHelpers.formatStatus(device.status))
                .fontSize(14)
                .fontColor(UIHelpers.getToneByStatus(device.status).text)
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Button('投喂')
              .fontSize(14)
              .fontColor('#FFFFFF')
              .backgroundColor(device.status === 'online' ? '#34C759' : '#CCCCCC')
              .borderRadius(8)
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .enabled(device.status === 'online' && this.viewModel.appState.feedingDeviceId !== device.id)
              .onClick(() => {
                this.viewModel.feedDevice(device.id);
              })

            if (this.viewModel.appState.feedingDeviceId === device.id) {
              LoadingProgress()
                .width(20)
                .height(20)
                .color('#34C759')
            }
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#FFFFFF')
          .borderRadius(8)
          .shadow({
            radius: 2,
            color: '#00000008',
            offsetX: 0,
            offsetY: 1
          })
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
  PlanListCard() {
    Column({ space: 12 }) {
      Text('计划模拟')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      if (this.viewModel.appState.plans.length > 0) {
        ForEach(this.viewModel.appState.plans, (plan: FeedingPlanSummary) => {
          Row({ space: 12 }) {
            Column({ space: 4 }) {
              Text(plan.planName)
                .fontSize(16)
                .fontColor('#333333')
                .fontWeight(FontWeight.Medium)
              
              Text(`${UIHelpers.formatPlanGram(plan.grams)} | ${plan.enabled ? '启用' : '禁用'}`)
                .fontSize(14)
                .fontColor(plan.enabled ? '#007AFF' : '#999999')
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Button('模拟')
              .fontSize(14)
              .fontColor('#FFFFFF')
              .backgroundColor(plan.enabled ? '#007AFF' : '#CCCCCC')
              .borderRadius(8)
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .enabled(plan.enabled && this.viewModel.appState.simulatingPlanId !== plan.id)
              .onClick(() => {
                this.viewModel.simulatePlan(plan.id);
              })

            if (this.viewModel.appState.simulatingPlanId === plan.id) {
              LoadingProgress()
                .width(20)
                .height(20)
                .color('#007AFF')
            }
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#FFFFFF')
          .borderRadius(8)
          .shadow({
            radius: 2,
            color: '#00000008',
            offsetX: 0,
            offsetY: 1
          })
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
  SimulationResultCard() {
    Column({ space: 12 }) {
      Text('模拟结果')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      ForEach(this.viewModel.appState.simulatedSlots, (slot: string) => {
        Row({ space: 12 }) {
          Text(slot)
            .fontSize(14)
            .fontColor('#333333')
            .layoutWeight(1)
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .backgroundColor('#F8F9FA')
        .borderRadius(6)
      })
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
}