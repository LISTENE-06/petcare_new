import { MainViewModel } from '../viewmodels/MainViewModel';
import { VIEW_CONSTANTS, AppState } from '../models/AppState';
import { DashboardView } from './DashboardView';
import { FeedingView } from './FeedingView';
import { PetsHealthView } from './PetsHealthView';
import { NotificationView } from './NotificationView';
import { SettingsView } from './SettingsView';

/**
 * 内容视图组件 - 根据当前活动视图显示对应内容
 */
@Component
export struct ContentView {
  @Link viewModel: MainViewModel;
  @Link appState: AppState;

  build() {
    Column() {
      // 状态消息
      if (this.appState.statusMessage) {
        Row() {
          Text(this.appState.statusMessage)
            .fontSize(12)
            .fontColor('#999999')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 4, bottom: 4 })
        .justifyContent(FlexAlign.Start)
      }

      // 主要内容区域
      Column() {
        this.renderCurrentView()
      }
      .width('100%')
    }
    .width('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  renderCurrentView() {
    if (this.appState.activeView === VIEW_CONSTANTS.DASHBOARD) {
      DashboardView({ viewModel: $viewModel, appState: $appState })
    } else if (this.appState.activeView === VIEW_CONSTANTS.FEEDING) {
      FeedingView({ viewModel: $viewModel })
    } else if (this.appState.activeView === VIEW_CONSTANTS.HEALTH || this.appState.activeView === VIEW_CONSTANTS.PETS) {
      PetsHealthView({ viewModel: $viewModel, appState: $appState })
    } else if (this.appState.activeView === VIEW_CONSTANTS.NOTIFICATIONS) {
      NotificationView({ viewModel: $viewModel })
    } else if (this.appState.activeView === VIEW_CONSTANTS.SETTINGS) {
      SettingsView({ viewModel: $viewModel })
    } else {
      DashboardView({ viewModel: $viewModel, appState: $appState })
    }
  }

  /**
   * 获取状态消息颜色
   */
  private getStatusColor(): string {
    const message = this.appState.statusMessage;
    if (message.includes('成功') || message.includes('完成') || message.includes('已更新')) {
      return '#34C759';
    } else if (message.includes('失败') || message.includes('错误')) {
      return '#FF3B30';
    } else if (message.includes('警告')) {
      return '#FF9500';
    } else {
      return '#007AFF';
    }
  }

  /**
   * 获取状态消息背景颜色
   */
  private getStatusBackgroundColor(): string {
    const message = this.appState.statusMessage;
    if (message.includes('成功') || message.includes('完成') || message.includes('已更新')) {
      return '#E8F5E8';
    } else if (message.includes('失败') || message.includes('错误')) {
      return '#FFE8E8';
    } else if (message.includes('警告')) {
      return '#FFF3E0';
    } else {
      return '#E8F4FF';
    }
  }
}