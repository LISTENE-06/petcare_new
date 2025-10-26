import { MainViewModel } from '../viewmodels/MainViewModel';
import { LoginView } from '../views/LoginView';
import { ToolbarView, NavigationView } from '../views/ToolbarView';
import { ContentView } from '../views/ContentView';
import { GlobalContext } from '../common/utils/GlobalContext';
import { AppState } from '../models/AppState';

/**
 * 主页面 - MVVM 架构的视图容器
 */
@Entry
@Component
struct Index {
  @State private viewModel: MainViewModel = new MainViewModel();
  @State private topInset: number = 0;
  @State private appState: AppState = this.viewModel.appState;

  async aboutToAppear(): Promise<void> {
    const inset: number = GlobalContext.getAvoidInset();
    if (this.topInset !== inset) {
      this.topInset = inset;
    }
    
    // 初始化 ViewModel
    await this.viewModel.initialize();
  }

  build() {
    Column({ space: 0 }) {
      if (!this.appState.tokens) {
        // 登录视图
        Scroll() {
          Column({ space: 16 }) {
            LoginView({ viewModel: $viewModel })
          }
          .padding({ left: 16, right: 16, top: this.topInset + 16, bottom: 24 });
        }
        .scrollBar(BarState.Off)
        .clip(false)
        .layoutWeight(1);
      } else {
        // 主应用视图
        Refresh({
          refreshing: this.appState.isRefreshing,
        }) {
          Scroll() {
            Column({ space: 16 }) {
              // 工具栏和导航
              Column({ space: 16 }) {
                ToolbarView({ viewModel: $viewModel })
                NavigationView({ viewModel: $viewModel })
              }
              .clip(false);

              Blank(24);

              // 内容区域
              ContentView({ viewModel: $viewModel })

              // 状态消息
              if (this.appState.statusMessage.length > 0) {
                Text(this.appState.statusMessage)
                  .fontSize(12)
                  .fontColor(this.getStatusMessageColor())
                  .padding({ top: 8, bottom: 8, left: 12, right: 12 })
                  .backgroundColor(this.getStatusMessageBackgroundColor())
                  .borderRadius(8)
                  .margin({ top: 8 });
              }
            }
            .padding({ left: 16, right: 16, top: this.topInset + 16, bottom: 24 });
          }
          .scrollBar(BarState.Off)
          .clip(false);
        }
        .onRefreshing(() => this.viewModel.handleRefresh())
        .layoutWeight(1);
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F7FB');
  }

  /**
   * 获取状态消息文字颜色
   */
  private getStatusMessageColor(): string {
    const message = this.appState.statusMessage;
    if (message.includes('错误') || message.includes('失败')) {
      return '#FF3B30';
    } else if (message.includes('警告')) {
      return '#FF9500';
    } else if (message.includes('成功')) {
      return '#34C759';
    }
    return '#666666';
  }

  /**
   * 获取状态消息背景颜色
   */
  private getStatusMessageBackgroundColor(): string {
    const message = this.appState.statusMessage;
    if (message.includes('错误') || message.includes('失败')) {
      return '#FF3B3010';
    } else if (message.includes('警告')) {
      return '#FF950010';
    } else if (message.includes('成功')) {
      return '#34C75910';
    }
    return '#F0F0F0';
  }
}

