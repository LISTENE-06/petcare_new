import { MainViewModel } from '../viewmodels/MainViewModel';
import { UIHelpers } from '../models/UIHelpers';
import { AlertItem } from '../common/api/ApiTypes';

/**
 * 通知视图组件
 */
@Component
export struct NotificationView {
  @Link viewModel: MainViewModel;

  build() {
    Scroll() {
      Column({ space: 16 }) {
        Text('通知中心')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)

        // 警报通知
        if (this.viewModel.appState.alerts.length > 0) {
          this.AlertSection()
        }

        // 系统通知
        this.SystemNotificationSection()

        // 操作历史
        this.OperationHistorySection()
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  AlertSection() {
    Column({ space: 12 }) {
      Text('警报通知')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      ForEach(this.viewModel.appState.alerts, (alert: AlertItem) => {
        this.AlertCard(alert)
      })
    }
    .width('100%')
  }

  @Builder
  AlertCard(alert: AlertItem) {
    Row({ space: 12 }) {
      Circle({ width: 8, height: 8 })
              .fill(UIHelpers.getToneStyleByAlertLevel(alert.level).text)

      Column({ space: 4 }) {
        Text(alert.message)
          .fontSize(16)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)

        Text(alert.triggeredAt)
          .fontSize(12)
          .fontColor('#999999')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text(UIHelpers.formatAlertLevel(alert.level))
        .fontSize(12)
                .fontColor(UIHelpers.getToneStyleByAlertLevel(alert.level).text)
        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
        .backgroundColor(UIHelpers.getToneStyleByAlertLevel(alert.level).background)
        .borderRadius(8)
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
  SystemNotificationSection() {
    Column({ space: 12 }) {
      Text('系统通知')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      this.NotificationCard('系统更新', '新版本已发布，建议及时更新', '2小时前', 'info')
      this.NotificationCard('设备维护', '设备将于今晚进行例行维护', '1天前', 'warning')
      this.NotificationCard('数据备份', '数据备份已完成', '2天前', 'success')
    }
    .width('100%')
  }

  @Builder
  NotificationCard(title: string, message: string, time: string, type: string) {
    Row({ space: 12 }) {
      Circle({ width: 40, height: 40 })
        .fill(this.getNotificationIconColor(type))
        .overlay(() => {
          Text(this.getNotificationIcon(type))
            .fontSize(16)
            .fontColor('#FFFFFF')
        }, { align: Alignment.Center })

      Column({ space: 4 }) {
        Text(title)
          .fontSize(16)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)

        Text(message)
          .fontSize(14)
          .fontColor('#666666')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(time)
          .fontSize(12)
          .fontColor('#999999')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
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
  OperationHistorySection() {
    Column({ space: 12 }) {
      Text('操作历史')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      this.OperationCard('手动喂食', '设备 #001', '刚刚')
      this.OperationCard('计划模拟', '计划 A', '5分钟前')
      this.OperationCard('数据刷新', '全部数据', '10分钟前')
      this.OperationCard('用户登录', '系统', '30分钟前')
    }
    .width('100%')
  }

  @Builder
  OperationCard(operation: string, target: string, time: string) {
    Row({ space: 12 }) {
      Circle({ width: 32, height: 32 })
        .fill('#E0E0E0')
        .overlay(() => {
          Text('•')
            .fontSize(16)
            .fontColor('#666666')
        }, { align: Alignment.Center })

      Column({ space: 2 }) {
        Text(`${operation} - ${target}`)
          .fontSize(14)
          .fontColor('#333333')

        Text(time)
          .fontSize(12)
          .fontColor('#999999')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#FFFFFF')
    .borderRadius(8)
  }

  private getNotificationIcon(type: string): string {
    switch (type) {
      case 'info':
        return 'i';
      case 'warning':
        return '!';
      case 'success':
        return '✓';
      default:
        return '•';
    }
  }

  private getNotificationIconColor(type: string): string {
    switch (type) {
      case 'info':
        return '#007AFF';
      case 'warning':
        return '#FF9500';
      case 'success':
        return '#34C759';
      default:
        return '#8E8E93';
    }
  }
}