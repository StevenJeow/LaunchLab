export interface Rocket {
  id: string
  name: string
  nameEn: string
  country: string
  manufacturer: string
  agency: string
  description: string
  imageUrl: string
  images?: string[]
  flag: string
  height: number
  diameter: number
  leo: number
  detail?: string
}

export interface RocketFile {
  updated: string
  source: string
  count: number
  rockets: Rocket[]
}
