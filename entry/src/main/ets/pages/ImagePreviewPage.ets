import { router, promptAction } from '@kit.ArkUI'
import { http } from '@kit.NetworkKit'
import { fileIo as fs } from '@kit.CoreFileKit'
import { photoAccessHelper } from '@kit.MediaLibraryKit'

@Entry
@Component
struct ImagePreviewPage {
  @State images: string[] = []
  @State index: number = 0
  @State saving: boolean = false

  aboutToAppear(): void {
    const p = router.getParams() as Record<string, Object>
    if (p && p['images']) {
      this.images = p['images'] as string[]
    }
    if (p && p['index'] !== undefined) {
      this.index = Number(p['index'])
    }
  }

  async saveCurrent(): Promise<void> {
    if (this.saving || this.images.length === 0) {
      return
    }
    this.saving = true
    const url: string = this.images[this.index]
    const ctx = getContext(this)
    const filePath: string = ctx.cacheDir + '/preview_' + Date.now() + '.jpg'
    const req = http.createHttp()
    try {
      // ① 下载图片到沙箱
      const resp = await req.request(url, {
        expectDataType: http.HttpDataType.ARRAY_BUFFER,
        connectTimeout: 15000,
        readTimeout: 60000
      })
      if (resp.responseCode !== 200) {
        throw new Error('下载失败 ' + resp.responseCode)
      }
      const file = fs.openSync(filePath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC)
      fs.writeSync(file.fd, resp.result as ArrayBuffer)
      fs.closeSync(file)

      // ② 弹出系统保存对话框，拿到目标 uri（不需要图库写权限）
      const config: photoAccessHelper.PhotoCreationConfig = {
        title: 'launchlab_' + Date.now(),
        fileNameExtension: 'jpg',
        photoType: photoAccessHelper.PhotoType.IMAGE
      }
      const uris: Array<string> = await photoAccessHelper.showAssetsCreationDialog([filePath], [config])
      if (uris.length === 0) {
        promptAction.showToast({ message: '已取消保存' })
        return
      }

      // ③ 把沙箱文件写入系统给的 uri
      const dest = fs.openSync(uris[0], fs.OpenMode.READ_WRITE)
      fs.copyFileSync(filePath, dest.fd)
      fs.closeSync(dest)

      promptAction.showToast({ message: '已保存到图库' })
    } catch (e) {
      promptAction.showToast({ message: '保存失败：' + (e as Error).message })
    } finally {
      req.destroy()
      try {
        if (fs.accessSync(filePath)) {
          fs.unlinkSync(filePath)
        }
      } catch (err) {
        console.error('清理缓存失败: ' + (err as Error).message)
      }
      this.saving = false
    }
  }

  build() {
    Stack() {
      // 图片区：左右滑动切换
      Swiper() {
        ForEach(this.images, (url: string) => {
          Image(url)
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Contain)
            .gesture(
              LongPressGesture({ repeat: false, duration: 600 })
                .onAction(() => {
                  this.saveCurrent()
                })
            )
        }, (url: string, i: number) => i + '_' + url)
      }
      .index(this.index)
      .indicator(false)
      .loop(false)
      .width('100%')
      .height('100%')
      .onChange((i: number) => {
        this.index = i
      })

      // 顶部栏：返回 + 页码
      Row() {
        Button({ type: ButtonType.Circle }) {
          SymbolGlyph($r('sys.symbol.chevron_left'))
            .fontSize(22)
            .fontColor([Color.White])
        }
        .width(40)
        .height(40)
        .backgroundColor('rgba(0,0,0,0.35)')
        .onClick(() => router.back())

        Blank()

        Text((this.index + 1) + ' / ' + this.images.length)
          .fontSize(16)
          .fontColor(Color.White)
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .backgroundColor('rgba(0,0,0,0.35)')
          .borderRadius(12)
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 8 })
      .position({ left: 0, top: 0 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Black)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
