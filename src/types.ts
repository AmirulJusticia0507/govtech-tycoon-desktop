export type Agency = {
  id: string
  name: string
  short: string
  x: number
  y: number
  demand: number
  capacity: number
  integrated: boolean
  servers: number
  staff: number
}

export type Ticket = { id: number; agencyId: string; title: string; age: number }
export type Incident = { id: number; title: string; severity: 'warning' | 'critical'; agencyId: string }

export type GameState = {
  day: number
  budget: number
  satisfaction: number
  cloudResearch: boolean
  speed: 0 | 1 | 2 | 4
  agencies: Agency[]
  tickets: Ticket[]
  incidents: Incident[]
}
