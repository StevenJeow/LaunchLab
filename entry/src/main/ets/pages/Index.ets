import {font} from '@kit.ArkUI'
import {router} from  '@kit.ArkUI'
@Entry
@Component
struct Index {
  aboutToAppear(): void {
    font.registerFont({
      familyName: 'AppSerif',
      familySrc: $rawfile('LiberationSerif-BoldItalic.ttf')
    });
  }
  build() {
    Column(){
      Blank().height(170)
      Text('LaunchLab')
        .fontFamily('AppSerif')
        .fontSize(60)
        .fontWeight(FontWeight.Bold)
        .fontColor('#000')
      Blank().height(5)
      Button({ type: ButtonType.Normal }) {
        Row({ space: 8 }) {
          Text('󰀩')
            .width(18)
            .height(18)
            .fontColor('#0b3d92')

          Text('搜索火箭、发射任务、航天知识…')
            .fontSize(14)
            .fontColor('#8A93A6')
            .layoutWeight(1)
            .textAlign(TextAlign.Start)
        }
        .width('100%')
        .height('100%')
        .padding({ left: 14, right: 14 })

      }
      .width('100%')
      .height(44)
      .backgroundColor('#fff')
      .border({ width: 2, color: '#0b3d92', radius: 22 })
      .onClick(()=>router.pushUrl({url:'pages/SearchPage'}))

    }
    .alignItems(HorizontalAlign.Center)
    .margin({left:12,right:12})
    .padding({ top: 30 })
  }
}