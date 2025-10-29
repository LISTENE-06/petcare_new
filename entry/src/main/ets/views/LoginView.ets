import { MainViewModel } from '../viewmodels/MainViewModel';

/**
 * 登录视图组件
 */
@Component
export struct LoginView {
  @Link viewModel: MainViewModel;
  @State private username: string = '';
  @State private password: string = '';
  @State private baseUrl: string = '';
  @State private rememberPassword: boolean = false;

  async aboutToAppear() {
    // 预填服务器地址与已保存的登录信息
    const saved = await this.viewModel.getSavedLogin();
    this.baseUrl = saved.baseUrl || this.viewModel.appState.apiBaseUrl;
    if (saved.username) this.username = saved.username;
    if (saved.rememberPassword && saved.password) {
      this.password = saved.password;
      this.rememberPassword = true;
    } else {
      this.rememberPassword = false;
    }
  }

  build() {
    Column({ space: 20 }) {
      // 标题
      Text('宠物护理系统')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ bottom: 30 })

      // 服务器地址输入
      Column({ space: 8 }) {
        Text('服务器地址')
          .fontSize(16)
          .fontColor('#666666')
          .alignSelf(ItemAlign.Start)
        
        TextInput({ placeholder: '请输入服务器地址', text: this.baseUrl })
          .height(48)
          .borderRadius(8)
          .backgroundColor('#F5F5F5')
          .padding({ left: 16, right: 16 })
          .onChange((value: string) => {
            this.baseUrl = value;
          })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      // 用户名输入
      Column({ space: 8 }) {
        Text('用户名')
          .fontSize(16)
          .fontColor('#666666')
          .alignSelf(ItemAlign.Start)
        
        TextInput({ placeholder: '请输入用户名', text: this.username })
          .height(48)
          .borderRadius(8)
          .backgroundColor('#F5F5F5')
          .padding({ left: 16, right: 16 })
          .onChange((value: string) => {
            this.username = value;
          })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      // 密码输入
      Column({ space: 8 }) {
        Text('密码')
          .fontSize(16)
          .fontColor('#666666')
          .alignSelf(ItemAlign.Start)
        
        TextInput({ placeholder: '请输入密码', text: this.password })
          .type(InputType.Password)
          .height(48)
          .borderRadius(8)
          .backgroundColor('#F5F5F5')
          .padding({ left: 16, right: 16 })
          .onChange((value: string) => {
            this.password = value;
          })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      // 记住密码选项
      Row({ space: 8 }) {
        Checkbox()
          .select(this.rememberPassword)
          .onChange((selected: boolean) => {
            this.rememberPassword = selected;
          })
        Text('记住密码')
          .fontSize(14)
          .fontColor('#666666')
      }
      .alignItems(VerticalAlign.Center)
      .width('100%')

      // 登录按钮
      Button('登录')
        .width('100%')
        .height(48)
        .borderRadius(8)
        .backgroundColor(this.canLogin() ? '#007AFF' : '#CCCCCC')
        .fontColor(Color.White)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .enabled(this.canLogin() && !this.viewModel.appState.isLoading)
        .onClick(() => {
          this.handleLogin();
        })

      // 状态消息
      if (this.viewModel.appState.statusMessage) {
        Text(this.viewModel.appState.statusMessage)
          .fontSize(14)
          .fontColor(this.viewModel.appState.statusMessage.includes('成功') ? '#34C759' : '#FF3B30')
          .textAlign(TextAlign.Center)
          .width('100%')
      }

      // 加载指示器
      if (this.viewModel.appState.isLoading) {
        LoadingProgress()
          .width(32)
          .height(32)
          .color('#007AFF')
      }
    }
    .width('100%')
    .height('100%')
    .padding(24)
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#FFFFFF')
  }

  /**
   * 检查是否可以登录
   */
  private canLogin(): boolean {
    return this.username.trim().length > 0 && 
           this.password.trim().length > 0 && 
           this.baseUrl.trim().length > 0;
  }

  /**
   * 处理登录
   */
  private async handleLogin(): Promise<void> {
    if (!this.canLogin()) {
      return;
    }

    await this.viewModel.handleLogin(
      this.username.trim(),
      this.password.trim(),
      this.baseUrl.trim(),
      this.rememberPassword
    );
  }
}