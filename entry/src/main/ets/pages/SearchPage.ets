import {router} from '@kit.ArkUI'
import http from '@ohos.net.http'
import { RocketStore } from '../services/RocketStore'

/**
 * GET 请求，返回 JSON 对象
 */
export async function getJson<T>(url: string, timeout: number = 10000): Promise<T> {
  const req = http.createHttp()
  try {
    const resp = await req.request(url, {
      method: http.RequestMethod.GET,
      expectDataType: http.HttpDataType.STRING,
      connectTimeout: timeout,
      readTimeout: timeout,
      header: {
        'Accept': 'application/json'
      }
    })

    if (resp.responseCode !== 200) {
      throw new Error(`HTTP ${resp.responseCode}`)
    }

    const text = resp.result as string
    return JSON.parse(text) as T
  } finally {
    req.destroy()
  }
}

/**
 * POST 请求，返回 JSON 对象
 */
export async function postJson<T>(
  url: string,
  body: object,
  timeout: number = 10000
): Promise<T> {
  const req = http.createHttp()
  try {
    const resp = await req.request(url, {
      method: http.RequestMethod.POST,
      expectDataType: http.HttpDataType.STRING,
      connectTimeout: timeout,
      readTimeout: timeout,
      header: {
        'Content-Type': 'application/json',
        'Accept': 'application/json'
      },
      extraData: JSON.stringify(body)
    })

    if (resp.responseCode !== 200) {
      throw new Error(`HTTP ${resp.responseCode}`)
    }

    return JSON.parse(resp.result as string) as T
  } finally {
    req.destroy()
  }
}
const url:string='https://data.launchlab.stevenjeow.com/data/rockets.json'
interface RocketItem {
  id: string
  name: string
  nameEn: string
  country: string
  description: string
  imageUrl: string
  flag:string
  thumbUrl?: string
  imageSize?: number
  thumbSize?: number
}
interface RocketResponse {
  updated: string
  source: string
  count: number
  rockets: RocketItem[]
}
@Entry
@Component
struct SearchPage{
  @State keyword:string=''
  @State allRockets: RocketItem[] = []    // 全部数据
  @State results: RocketItem[] = []       // 搜索结果
  @State loading: boolean = true// 加载中
  @State isRefreshing: boolean = false


  aboutToAppear(): void {
    this.loadData()
  }

  async loadData(): Promise<void> {
    try {
      await RocketStore.ensure(getContext(this))
      const list = RocketStore.getAll().slice()
      list.sort((a: RocketItem, b: RocketItem) => (a.imageSize ?? 0) - (b.imageSize ?? 0))
      this.allRockets = list
      this.results = list
    } catch (e) {
      console.error('加载失败: ' + (e as Error).message)
    } finally {
      this.loading = false
    }
  }

  async onRefresh(): Promise<void> {
    await RocketStore.refresh(getContext(this))
    await this.loadData()      // 重新从 RocketStore 取列表
    this.isRefreshing = false
  }

  doSearch(kw: string): void {
    this.results = RocketStore.search(kw)
  }
  build() {
    Column(){
      Row(){
        Button({type:ButtonType.Circle}){
          SymbolGlyph($r('sys.symbol.chevron_left'))
            .fontSize(22)
            .fontColor(['#000'])
        }
          .width(40).height(40)
          .backgroundColor($r('sys.color.comp_background_tertiary'))
          .margin({left:12,right:8})
          .onClick(()=>router.back())
        Search({placeholder:'搜索火箭、发射任务、航天知识…'})
          .height(40)
          .layoutWeight(1)
          .borderRadius(20)
          .backgroundColor($r('sys.color.comp_background_tertiary'))
          .textFont({size:15})
          .placeholderFont({ size: 14 })
          .placeholderColor($r('sys.color.font_secondary'))
          .enterKeyType(EnterKeyType.Search)
          .onChange((v: string) => {
            this.keyword = v
          })
          .onSubmit((v: string) => {
            this.doSearch(v)
          })
          .margin({right:12})
      }
      if (this.loading) {
        LoadingProgress()
          .width(40)
          .height(40)
          .margin({ top: 60 })
      } else if (this.results.length === 0) {
        Column() {
          Text('🔭').fontSize(44).opacity(0.3)
          Text('没有找到相关火箭')
            .fontSize(14)
            .fontColor($r('sys.color.font_secondary'))
            .margin({ top: 10 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Refresh({ refreshing: $$this.isRefreshing }) {
        List({ space: 8 }) {
          ForEach(this.results, (item: RocketItem) => {
            ListItem() {
              Row() {
                Image(item.imageUrl)
                  .width(56)
                  .height(56)
                  .borderRadius(8)
                  .objectFit(ImageFit.Cover)
                  .backgroundColor($r('sys.color.comp_background_tertiary'))

                Column() {
                  Text(item.name)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })

                  Text(item.description)
                    .fontSize(12)
                    .fontColor($r('sys.color.font_secondary'))
                    .margin({ top: 4 })
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                .margin({ left: 12, right: 8 })

                Text(item.flag)
                  .fontSize(22)
              }
              .width('100%')
              .padding(12)
              .backgroundColor($r('sys.color.comp_background_secondary'))
              .borderRadius(12)
              .onClick(() => {
                router.pushUrl({ url: 'pages/RocketDetailPage', params: { id: item.id } })
              })
            }
          }, (item: RocketItem) => item.id)
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, top: 8 })
        .scrollBar(BarState.Off)

        }
        .onRefreshing(() => { this.onRefresh() })
      }
    }
    .padding({ top: 34 })
  }
}