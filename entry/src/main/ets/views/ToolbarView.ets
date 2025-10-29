import { MainViewModel } from '../viewmodels/MainViewModel';
import { VIEW_CONSTANTS, AppState } from '../models/AppState';

/**
 * 工具栏视图组件
 */
@Component
export struct ToolbarView {
  @Link viewModel: MainViewModel;

  build() {
    Row() {
      // 家庭与同步信息
      Row({ space: 12 }) {
        // 家庭选择（暂用标签，后续可改为下拉）
        Text(this.viewModel.appState.householdName || '我的家庭')
          .fontSize(16)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)

        // 最后同步时间
        Text(this.viewModel.appState.lastSync ? `最后同步 ${this.viewModel.appState.lastSync}` : '')
          .fontSize(12)
          .fontColor('#999999')
      }

      // 右侧留白占位（不再显示账号与登出）
      Blank()
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor(Color.Transparent)
    .shadow({
      radius: 4,
      color: '#00000010',
      offsetX: 0,
      offsetY: 2
    })
  }
}

/**
 * 导航栏视图组件
 */
@Component
export struct NavigationView {
  @Link viewModel: MainViewModel;
  @Link appState: AppState;

  build() {
    Row() {
      ForEach(this.viewModel.navItems, (viewId: number) => {
        this.NavigationItem(viewId)
      })
    }
    .width('100%')
    .height(76)
    .padding({ left: 8, right: 8, bottom: 8 })
    .backgroundColor(Color.Transparent)
    .justifyContent(FlexAlign.SpaceEvenly)
    .shadow({
      radius: 4,
      color: '#00000010',
      offsetX: 0,
      offsetY: -2
    })
  }

  @Builder
  NavigationItem(viewId: number) {
    Column({ space: 4 }) {
      Image(this.getNavIcon(viewId))
        .width(24)
        .height(24)
        .fillColor(this.isActiveView(viewId) ? '#007AFF' : '#999999')

      Text(this.getNavTitle(viewId))
        .fontSize(12)
        .fontColor(this.isActiveView(viewId) ? '#007AFF' : '#999999')
    }
    .width(60)
    .height(56)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.viewModel.switchView(viewId);
    })
  }

  /**
   * 获取导航图标
   */
  private getNavIcon(viewId: number): Resource {
    switch (viewId) {
      case VIEW_CONSTANTS.DASHBOARD:
        return $r('app.media.icon_dashboard');
      case VIEW_CONSTANTS.FEEDING:
        return $r('app.media.icon_feeding');
      case VIEW_CONSTANTS.HEALTH:
        return $r('app.media.icon_health');
      case VIEW_CONSTANTS.PETS:
        return $r('app.media.icon_pets');
      case VIEW_CONSTANTS.NOTIFICATIONS:
        return $r('app.media.icon_notifications');
      case VIEW_CONSTANTS.SETTINGS:
        return $r('app.media.icon_settings');
      default:
        return $r('app.media.icon_dashboard');
    }
  }

  /**
   * 获取导航标题
   */
  private getNavTitle(viewId: number): string {
    switch (viewId) {
      case VIEW_CONSTANTS.DASHBOARD:
        return '仪表盘';
      case VIEW_CONSTANTS.FEEDING:
        return '投喂';
      case VIEW_CONSTANTS.HEALTH:
        return '健康';
      case VIEW_CONSTANTS.PETS:
        return '宠物与健康';
      case VIEW_CONSTANTS.NOTIFICATIONS:
        return '通知';
      case VIEW_CONSTANTS.SETTINGS:
        return '设置';
      default:
        return '未知';
    }
  }

  /**
   * 检查是否为当前活动视图
   */
  private isActiveView(viewId: number): boolean {
    return this.appState.activeView === viewId;
  }
}