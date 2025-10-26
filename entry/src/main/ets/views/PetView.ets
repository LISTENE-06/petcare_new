import { MainViewModel } from '../viewmodels/MainViewModel';
import { PetProfile } from '../common/api/ApiTypes';

/**
 * 宠物视图组件
 */
@Component
export struct PetView {
  @Link viewModel: MainViewModel;

  build() {
    Scroll() {
      Column({ space: 16 }) {
        Text('宠物管理')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)

        if (this.viewModel.appState.pets.length > 0) {
          ForEach(this.viewModel.appState.pets, (pet: PetProfile) => {
            this.PetCard(pet)
          })
        } else {
          Text('暂无宠物数据')
            .fontSize(16)
            .fontColor('#999999')
            .textAlign(TextAlign.Center)
            .width('100%')
            .padding(40)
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
  PetCard(pet: PetProfile) {
    Column({ space: 12 }) {
      Row({ space: 12 }) {
        Circle({ width: 60, height: 60 })
          .fill('#E0E0E0')
          .overlay(() => {
            Text(pet.name.charAt(0))
              .fontSize(24)
              .fontColor('#666666')
              .fontWeight(FontWeight.Bold)
          }, { align: Alignment.Center })

        Column({ space: 4 }) {
          Text(pet.name)
            .fontSize(18)
            .fontColor('#333333')
            .fontWeight(FontWeight.Bold)

          Text(pet.breed ? `${pet.species} | ${pet.breed}` : `${pet.species}`)
            .fontSize(14)
            .fontColor('#666666')

          Text(`物种: ${pet.species}`)
            .fontSize(14)
            .fontColor('#666666')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Button('查看详情')
          .fontSize(14)
          .fontColor('#007AFF')
          .backgroundColor(Color.Transparent)
          .border({ width: 1, color: '#007AFF', radius: 16 })
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .onClick(() => {
            this.viewModel.selectPet(pet.id);
            this.viewModel.switchView(2); // 切换到健康视图
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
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