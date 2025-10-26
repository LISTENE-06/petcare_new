import { MainViewModel } from '../viewmodels/MainViewModel';
import { UIHelpers } from '../models/UIHelpers';
import { PetProfile, MetricPoint, MedicalRecord } from '../common/api/ApiTypes';

/**
 * 健康视图组件
 */
@Component
export struct HealthView {
  @Link viewModel: MainViewModel;

  build() {
    Scroll() {
      Column({ space: 16 }) {
        // 宠物选择
        this.PetSelectorCard()
        
        // 健康指标
        if (this.viewModel.appState.selectedPetId > 0) {
          this.HealthMetricsCard()
        }
        
        // 医疗记录
        if (this.viewModel.appState.medicalRecords.length > 0) {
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
  PetSelectorCard() {
    Column({ space: 12 }) {
      Text('选择宠物')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      if (this.viewModel.appState.pets.length > 0) {
        Row({ space: 8 }) {
          ForEach(this.viewModel.appState.pets, (pet: PetProfile) => {
            Button(pet.name)
              .fontSize(14)
              .fontColor(this.viewModel.appState.selectedPetId === pet.id ? '#FFFFFF' : '#007AFF')
              .backgroundColor(this.viewModel.appState.selectedPetId === pet.id ? '#007AFF' : Color.Transparent)
              .border({ width: 1, color: '#007AFF', radius: 16 })
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .onClick(() => {
                this.viewModel.selectPet(pet.id);
              })
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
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
  HealthMetricsCard() {
    Column({ space: 16 }) {
      Text('健康指标')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      // 体重指标
      this.MetricSection('体重', this.viewModel.appState.weightMetrics, 'kg', '#FF6B6B')
      
      // 摄入量指标
      this.MetricSection('摄入量', this.viewModel.appState.intakeMetrics, 'g', '#4ECDC4')
      
      // 活动量指标
      this.MetricSection('活动量', this.viewModel.appState.activityMetrics, '步', '#45B7D1')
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

      ForEach(this.viewModel.appState.medicalRecords, (record: MedicalRecord) => {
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