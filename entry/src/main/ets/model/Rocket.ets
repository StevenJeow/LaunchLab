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
  family: string
  variant: string
  manufacturer: string
  country: string
  status: string
  height: number
  diameter: number
  launchMass: number
  leo: number
  gto: number
  sso: number
  stages: number
  maidenFlight: string
  launchCost: string
  totalLaunches: number
  successLaunches: number
  failLaunches: number
  description: string
  imageUrl: string
  wikiUrl: string
  flag: string
  overview: string
  development: string
  features: string[]
  timeline: TimelineItem[]
  agency: string
  launchSite: string
  serviceStatus: string
  purpose: string
  construction: string
  stageDetail: StageItem[]
  fairing: Fairing
  iterations: IterationItem[]
  images?: string[]
  thumbUrl?: string
  imageSize?: number
  thumbSize?: number
}

export interface RocketFile {
  updated: string
  source: string
  count: number
  rockets: Rocket[]
}