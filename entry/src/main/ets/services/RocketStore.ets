import { http } from '@kit.NetworkKit'
import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import { Rocket, RocketFile } from '../model/Rocket'

const DATA_URL: string = 'https://data.launchlab.stevenjeow.com/data/rockets.json'
const STORE_NAME: string = 'launchlab_cache'
const KEY_JSON: string = 'rockets_json'
const KEY_TIME: string = 'rockets_time'
const TTL: number = 0

export class RocketStore {
  private static rockets: Rocket[] = []
  private static updated: string = ''
  private static ready: boolean = false
  private static task: Promise<void> | null = null

  static isReady(): boolean {
    return RocketStore.ready
  }

  static getUpdated(): string {
    return RocketStore.updated
  }

  static async ensure(context: common.Context): Promise<void> {
    if (RocketStore.ready) {
      return
    }
    if (RocketStore.task !== null) {
      return RocketStore.task
    }
    RocketStore.task = RocketStore.load(context).finally(() => {
      RocketStore.task = null
    })
    return RocketStore.task
  }

  static async refresh(context: common.Context): Promise<boolean> {
    try {
      const text: string = await RocketStore.fetchText(DATA_URL)
      RocketStore.apply(JSON.parse(text) as RocketFile)
      const store = await preferences.getPreferences(context, STORE_NAME)
      await store.put(KEY_JSON, text)
      await store.put(KEY_TIME, Date.now())
      await store.flush()
      return true
    } catch (e) {
      console.error('刷新失败: ' + (e as Error).message)
      return false
    }
  }

  static getAll(): Rocket[] {
    return RocketStore.rockets
  }

  static getById(id: string): Rocket | null {
    for (let i = 0; i < RocketStore.rockets.length; i++) {
      if (RocketStore.rockets[i].id === id) {
        return RocketStore.rockets[i]
      }
    }
    return null
  }

  static search(keyword: string): Rocket[] {
    const k: string = keyword.trim().toLowerCase()
    if (k.length === 0) {
      return RocketStore.rockets
    }
    return RocketStore.rockets.filter((r: Rocket): boolean =>
    r.name.toLowerCase().includes(k) || r.nameEn.toLowerCase().includes(k))
  }
  private static async load(context: common.Context): Promise<void> {
    try {
      const store = await preferences.getPreferences(context, STORE_NAME)
      const json = store.getSync(KEY_JSON, '') as string
      const ts = store.getSync(KEY_TIME, 0) as number
      if (json.length > 0 && (Date.now() - ts) < TTL) {
        RocketStore.apply(JSON.parse(json) as RocketFile)
        return
      }
    } catch (e) {
      console.error('读缓存失败: ' + (e as Error).message)
    }

    try {
      const text: string = await RocketStore.fetchText(DATA_URL)
      RocketStore.apply(JSON.parse(text) as RocketFile)
      const store = await preferences.getPreferences(context, STORE_NAME)
      await store.put(KEY_JSON, text)
      await store.put(KEY_TIME, Date.now())
      await store.flush()
    } catch (e) {
      console.error('网络加载失败: ' + (e as Error).message)
      if (!RocketStore.ready) {
        try {
          const store = await preferences.getPreferences(context, STORE_NAME)
          const json = store.getSync(KEY_JSON, '') as string
          if (json.length > 0) {
            RocketStore.apply(JSON.parse(json) as RocketFile)
          }
        } catch (e2) {
          console.error('兜底缓存也失败')
        }
      }
    }
  }

  private static apply(file: RocketFile): void {
    RocketStore.rockets = file.rockets
    RocketStore.updated = file.updated
    RocketStore.ready = true
  }

  private static async fetchText(url: string): Promise<string> {
    const req = http.createHttp()
    try {
      const resp = await req.request(url, {
        method: http.RequestMethod.GET,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 15000,
        readTimeout: 15000,
        header: { 'Accept': 'application/json' }
      })
      if (resp.responseCode !== 200) {
        throw new Error('HTTP ' + resp.responseCode)
      }
      return resp.result as string
    } finally {
      req.destroy()
    }
  }
}