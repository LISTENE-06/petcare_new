import { MainViewModel } from '../viewmodels/MainViewModel';

/**
 * 设置视图组件
 */
@Component
export struct SettingsView {
  @Link viewModel: MainViewModel;

  build() {
    Scroll() {
      Column({ space: 16 }) {
        Text('设置')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)

        // 账户设置
        this.AccountSection()

        // 应用设置
        this.AppSettingsSection()

        // 设备设置
        this.DeviceSettingsSection()

        // 关于
        this.AboutSection()
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  AccountSection() {
    Column({ space: 12 }) {
      Text('账户设置')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      Column({ space: 0 }) {
        this.SettingItem('用户信息', this.viewModel.appState.username || '未登录', () => {})
        this.SettingItem('服务器地址', this.viewModel.appState.apiBaseUrl, () => {})
        this.SettingItem('修改密码', '', () => {})
        this.SettingItem('退出登录', '', () => {
          this.viewModel.logout()
        }, true)
      }
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
    }
    .width('100%')
  }

  @Builder
  AppSettingsSection() {
    Column({ space: 12 }) {
      Text('应用设置')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      Column({ space: 0 }) {
        this.SettingItem('自动刷新', '开启', () => {})
        this.SettingItem('推送通知', '开启', () => {})
        this.SettingItem('数据缓存', '清除缓存', () => {})
        this.SettingItem('语言设置', '中文', () => {})
      }
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
    }
    .width('100%')
  }

  @Builder
  DeviceSettingsSection() {
    Column({ space: 12 }) {
      Text('设备设置')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      Column({ space: 0 }) {
        this.SettingItem('设备管理', `${this.viewModel.appState.devices.length} 台设备`, () => {})
        this.SettingItem('喂食计划', `${this.viewModel.appState.plans.length} 个计划`, () => {})
        this.SettingItem('设备校准', '', () => {})
        this.SettingItem('固件更新', '检查更新', () => {})
      }
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
    }
    .width('100%')
  }

  @Builder
  AboutSection() {
    Column({ space: 12 }) {
      Text('关于')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      Column({ space: 0 }) {
        this.SettingItem('应用版本', '1.0.0', () => {})
        this.SettingItem('用户协议', '', () => {})
        this.SettingItem('隐私政策', '', () => {})
        this.SettingItem('意见反馈', '', () => {})
      }
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
    }
    .width('100%')
  }

  @Builder
  SettingItem(title: string, value: string, onClick: () => void, isDanger: boolean = false) {
    Row({ space: 12 }) {
      Text(title)
        .fontSize(16)
        .fontColor(isDanger ? '#FF3B30' : '#333333')
        .layoutWeight(1)

      if (value) {
        Text(value)
          .fontSize(14)
          .fontColor('#999999')
      }

      Text('>')
        .fontSize(16)
        .fontColor('#C7C7CC')
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .onClick(onClick)
    .gesture(
      TapGesture()
        .onAction(() => {
          onClick()
        })
    )
  }
}