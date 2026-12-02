import { defineStore } from 'pinia'
import { invoke } from '@tauri-apps/api/core'
import type { GameState } from '../types'

let simulationWorker: Worker | undefined
const initialState = (): GameState => ({
  day: 1, budget: 2_500_000_000, satisfaction: 78, cloudResearch: false, speed: 1,
  agencies: [
    { id: 'dukcapil', name: 'Dukcapil', short: 'DUK', x: 25, y: 32, demand: 74, capacity: 150, integrated: true, servers: 2, staff: 0 },
    { id: 'dinsos', name: 'Dinas Sosial', short: 'SOS', x: 52, y: 24, demand: 48, capacity: 75, integrated: false, servers: 1, staff: 0 },
    { id: 'perizinan', name: 'Perizinan', short: 'IZN', x: 73, y: 40, demand: 82, capacity: 75, integrated: false, servers: 1, staff: 0 },
    { id: 'dishub', name: 'Dishub', short: 'HUB', x: 37, y: 67, demand: 38, capacity: 75, integrated: true, servers: 1, staff: 0 },
  ],
  tickets: [
    { id: 1, agencyId: 'perizinan', title: 'Permohonan izin belum diproses', age: 1 },
    { id: 2, agencyId: 'dinsos', title: 'Data penerima bantuan tidak sinkron', age: 1 },
    { id: 3, agencyId: 'dukcapil', title: 'Antrean layanan kependudukan meningkat', age: 1 },
  ],
  incidents: [],
})

export const useGameStore = defineStore('game', {
  state: () => ({ ...initialState(), engineStatus: 'loading' as 'loading' | 'ready' | 'error', engineError: '' }),
  actions: {
    startEngine() {
      if (typeof Worker === 'undefined') return
      const worker = new Worker(new URL('../simulation.worker.ts', import.meta.url), { type: 'module' })
      worker.onmessage = ({ data }: MessageEvent<{ type: string; state?: GameState; message?: string }>) => {
        if (data.type === 'state' && data.state) {
          const speed = this.speed
          Object.assign(this, data.state, { speed, engineStatus: 'ready' })
        }
        if (data.type === 'error') { this.engineStatus = 'error'; this.engineError = data.message ?? 'Core gagal dimuat' }
      }
      simulationWorker = worker
      if (this.engineStatus === 'ready') worker.postMessage({ type: 'restore', value: JSON.stringify(this.$state) })
    },
    stopEngine() { simulationWorker?.terminate(); simulationWorker = undefined },
    tick() { simulationWorker?.postMessage({ type: 'tick' }) },
    setSpeed(speed: GameState['speed']) { this.speed = speed },
    integrate(id: string) {
      simulationWorker?.postMessage({ type: 'command', value: `integrate:${id}` })
    },
    addServer(id: string) {
      simulationWorker?.postMessage({ type: 'command', value: `server:${id}` })
    },
    hireTechnician(id: string) { simulationWorker?.postMessage({ type: 'command', value: `staff:${id}` }) },
    researchCloud() { simulationWorker?.postMessage({ type: 'command', value: 'research:cloud' }) },
    resolveIncident(id: number) { const incident = this.incidents.find((item) => item.id === id); if (incident) simulationWorker?.postMessage({ type: 'command', value: `resolve:${incident.title}` }) },
    resolveTicket(id: number) { simulationWorker?.postMessage({ type: 'command', value: `ticket:${id}` }) },
    async save() {
      const payload = JSON.stringify(this.$state)
      if ('__TAURI_INTERNALS__' in window) await invoke('save_game', { payload })
      else localStorage.setItem('govtech-save', payload)
    },
    async load() {
      const raw = '__TAURI_INTERNALS__' in window
        ? await invoke<string>('load_game')
        : localStorage.getItem('govtech-save')
      if (raw) {
        Object.assign(this, JSON.parse(raw) as GameState)
        simulationWorker?.postMessage({ type: 'restore', value: raw })
      }
    },
  },
})
