export interface TimelineItem {
  date: string
  event: string
}

export interface StageItem {
  name: string
  count: string
  engine: string
  thrust: string
  isp: string
  burnTime: string
}

export interface IterationItem {
  year: string
  desc: string
  iterations: IterationItem[]
}

export interface Fairing {
  diameter: string
  length: string
}

export interface Rocket {
  id: string
  name: string
  nameEn: string
  country: string
  manufacturer: string
  agency: string
  description: string
  imageUrl: string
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