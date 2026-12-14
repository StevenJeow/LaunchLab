import { router } from '@kit.ArkUI'
import { Rocket } from '../model/Rocket'
import { RocketStore } from '../services/RocketStore'
import { display } from '@kit.ArkUI'

@Entry
@Component
struct RocketDetailPage {
  @State rocket: Rocket | null = null
  @State loading: boolean = true
  @State errMsg: string = ''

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
    Column(){
      Stack({ alignContent: Alignment.BottomStart }){
        Image(this.rocket?.imageUrl)
          .width('100%')
          .aspectRatio(3 / 4)
          .objectFit(ImageFit.Cover)
        Button({type:ButtonType.Circle}){
          SymbolGlyph($r('sys.symbol.chevron_left'))
            .fontSize(22)
            .fontColor(['#fff'])
        }
        .width(40).height(40)
        .backgroundColor('rgba(0,0,0,0.35)')
        .position({ left: 12, top: 34 })
        .onClick(()=>router.back())

      }
    }
  }
}