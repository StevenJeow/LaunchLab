import { router } from '@kit.ArkUI'
import { Rocket } from '../model/Rocket'
import { RocketStore } from '../services/RocketStore'
import { display } from '@kit.ArkUI'
import { Markdown, MarkdownController } from '@luvi/lv-markdown-in'

@Entry
@Component
struct RocketDetailPage {
  @State rocket: Rocket | null = null
  @State loading: boolean = true
  @State errMsg: string = ''
  private mdController: MarkdownController = new MarkdownController()

  private fmt(v: number | undefined, unit: string): string {
    if (v === undefined || v === null) {
      return '—'
    }
    return v + ' ' + unit
  }

  @Builder
  basicItem(label: string, value: string) {
    Column() {
      Text(label)
        .fontSize(12)
        .fontColor($r('sys.color.font_secondary'))
      Text(value)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .margin({ top: 4 })
    }
    .alignItems(HorizontalAlign.Start)
    .width('50%')
    .padding({ top: 10, bottom: 10 })
  }

  @Builder
  infoRow(label: string, value: string) {
    Row({space:8}) {
      Text(label)
        .fontSize(14)
        .fontColor($r('sys.color.font_secondary'))
        .width(80)
      Text(value)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .textAlign(TextAlign.End)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
  }

  aboutToAppear(): void {
    this.init()
  }

  async init(): Promise<void> {
    // ① 接参数
    const params = router.getParams() as Record<string, Object>
    const id: string = params && params['id'] ? String(params['id']) : ''

    // ② 先查内存
    let r: Rocket | null = RocketStore.getById(id)

    // ③ 没有就等一次加载
    if (r === null) {
      await RocketStore.ensure(getContext(this))
      r = RocketStore.getById(id)
    }

    // ④ 还是没有就报错
    if (r === null) {
      this.errMsg = '未找到该型号'
      this.loading = false
      return
    }

    this.rocket = r
    this.loading = false
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Scroll() {
        Column() {
          Stack({ alignContent: Alignment.BottomStart }) {
            Image(this.rocket?.imageUrl)
              .width('100%')
              .aspectRatio(3 / 4)
              .objectFit(ImageFit.Cover)
            Column() {
              Text(this.rocket?.name)
                .fontSize(26)
                .fontWeight(FontWeight.Bold)
                .fontColor(Color.White)

              Divider()
                .width(40)
                .strokeWidth(2)
                .color('rgba(255,255,255,1.0)')
                .margin({ top: 8, bottom: 8 })

              Text(this.rocket?.description)
                .fontSize(12)
                .fontColor('rgba(255,255,255,0.75)')
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .alignItems(HorizontalAlign.Start)
            .padding({ left: 20, right: 20, bottom: 20 })


          }

          Blank().height(8)
          Column() {
            this.infoRow('名称', this.rocket?.name ?? '—')
            this.infoRow('国家', this.rocket?.country ?? '—')
            this.infoRow('研制机构', this.rocket?.agency ?? this.rocket?.manufacturer ?? '—')
            this.infoRow('高度', this.fmt(this.rocket?.height, 'm'))
            this.infoRow('直径', this.fmt(this.rocket?.diameter, 'm'))
            this.infoRow('LEO 运力', this.fmt(this.rocket?.leo, 'kg'))
          }
          .padding({
            left: 16,
            right: 16,
            top: 6,
            bottom: 6
          })
          .backgroundColor($r('sys.color.comp_background_secondary'))
          .borderRadius(12)
          .margin({
            left: 16,
            right: 16,
            top: 16,
            bottom: 24
          })

          if (this.rocket !== null) {
            Markdown({ controller: this.mdController, text: this.rocket.detail ?? '' })
              .width('100%')
              .padding({
                left: 16,
                right: 16,
                top: 8,
                bottom: 24
              })
          }
        }
      }
      .width('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.None)
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])

      Button({ type: ButtonType.Circle }) {
        SymbolGlyph($r('sys.symbol.chevron_left'))
          .fontSize(22)
          .fontColor(['#fff'])
      }
      .width(40)
      .height(40)
      .backgroundColor('rgba(0,0,0,0.35)')
      .position({ left: 12, top: 34 })
      .onClick(() => router.back())
    }
  }
}