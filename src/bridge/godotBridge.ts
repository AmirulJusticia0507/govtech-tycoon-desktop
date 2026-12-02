import type { Agency } from '../types'

export function updateCityState(agencies: Agency[]) {
  window.dispatchEvent(new CustomEvent('govtech:city-state', { detail: agencies }))
}

export function onBuildingSelected(callback: (agencyId: string) => void) {
  const handler = (event: Event) => callback((event as CustomEvent<string>).detail)
  window.addEventListener('govtech:building-selected', handler)
  return () => window.removeEventListener('govtech:building-selected', handler)
}
