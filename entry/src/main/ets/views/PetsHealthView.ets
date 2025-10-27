import { MainViewModel } from '../viewmodels/MainViewModel';
import { AppState } from '../models/AppState';
import { PetProfile, MetricPoint, MedicalRecord } from '../common/api/ApiTypes';
import { UIHelpers } from '../models/UIHelpers';

/**
 * 宠物与健康合并视图组件
 */
@Component
export struct PetsHealthView {
  @Link viewModel: MainViewModel;
  @Link appState: AppState;

  build() {
    Scroll() {
      Column({ space: 16 }) {
        // 标题
        Text('宠物与健康')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)

        // 宠物列表（来自原 PetView）
        this.PetListSection()

        // 健康指标（来自原 HealthView）
        if (this.appState.selectedPetId > 0) {
          this.HealthMetricsCard()
        }

        // 医疗记录（来自原 HealthView）
        if (this.appState.medicalRecords.length > 0) {
          this.MedicalRecordsCard()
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
  PetListSection() {
    Column({ space: 12 }) {
      Text('宠物管理')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      if (this.appState.pets.length > 0) {
        ForEach(this.appState.pets, (pet: PetProfile) => {
          this.PetCard(pet)
        })
      } else {
        Text('暂无宠物数据')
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
            // 不切换视图，直接在同页展示健康数据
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

  @Builder
  HealthMetricsCard() {
    Column({ space: 16 }) {
      Text('健康指标')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      // 体重指标
      this.MetricSection('体重', this.appState.weightMetrics, 'kg', '#FF6B6B')
      
      // 摄入量指标
      this.MetricSection('摄入量', this.appState.intakeMetrics, 'g', '#4ECDC4')
      
      // 活动量指标
      this.MetricSection('活动量', this.appState.activityMetrics, '步', '#45B7D1')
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
  MetricSection(title: string, metrics: MetricPoint[], unit: string, color: string) {
    Column({ space: 8 }) {
      Text(title)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      if (metrics.length > 0) {
        Row({ space: 12 }) {
          ForEach(metrics.slice(-7), (metric: MetricPoint) => {
            Column({ space: 4 }) {
              Text(`${metric.value}${unit}`)
                .fontSize(14)
                .fontColor(color)
                .fontWeight(FontWeight.Medium)
              
              Text(metric.timestamp)
                .fontSize(12)
                .fontColor('#999999')
            }
            .alignItems(HorizontalAlign.Center)
            .layoutWeight(1)
          })
        }
        .width('100%')
      } else {
        Text(`暂无${title}数据`)
          .fontSize(14)
          .fontColor('#999999')
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding(10)
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#F8F9FA')
    .borderRadius(8)
  }

  @Builder
  MedicalRecordsCard() {
    Column({ space: 12 }) {
      Text('医疗记录')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      ForEach(this.appState.medicalRecords, (record: MedicalRecord) => {
        Column({ space: 8 }) {
          Row() {
            Text(record.recordType)
              .fontSize(16)
              .fontColor('#333333')
              .fontWeight(FontWeight.Medium)
            
            Blank()
            
            Text(record.scheduledAt ? record.scheduledAt : record.createdAt)
              .fontSize(14)
              .fontColor('#666666')
          }
          .width('100%')

          Text(record.description)
            .fontSize(14)
            .fontColor('#666666')
            .maxLines(3)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .alignSelf(ItemAlign.Start)

          if (record.status) {
            Text(UIHelpers.formatMedicalStatus(record.status))
              .fontSize(12)
              .fontColor(UIHelpers.getToneByMedicalStatus(record.status).text)
              .alignSelf(ItemAlign.Start)
          }
        }
        .width('100%')
        .padding(12)
        .backgroundColor('#F8F9FA')
        .borderRadius(8)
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