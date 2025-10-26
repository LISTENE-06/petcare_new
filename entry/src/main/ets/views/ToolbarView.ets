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
      // 刷新按钮
      Button() {
        Image($r('app.media.startIcon'))
          .width(20)
          .height(20)
          .fillColor(Color.White)
      }
      .width(40)
      .height(40)
      .borderRadius(20)
      .backgroundColor('#007AFF')
      .enabled(!this.viewModel.appState.isRefreshing)
      .onClick(() => {
        this.viewModel.handleRefresh();
      })

      Blank()

      // 用户信息
      Row({ space: 8 }) {
        Text(this.viewModel.appState.username)
          .fontSize(16)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)

        // 登出按钮
        Button('登出')
          .fontSize(14)
          .fontColor('#FF3B30')
          .backgroundColor(Color.Transparent)
          .border({ width: 1, color: '#FF3B30', radius: 16 })
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .onClick(() => {
            this.viewModel.logout();
          })
      }
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor('#FFFFFF')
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
    .height(60)
    .padding({ left: 8, right: 8 })
    .backgroundColor('#FFFFFF')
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
    .height(48)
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
        return '宠物';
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