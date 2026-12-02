import type { Agency } from '../types'

export function updateCityState(agencies: Agency[], frame: HTMLIFrameElement | null) {
  frame?.contentWindow?.postMessage(JSON.stringify({ type: 'city-state', payload: JSON.stringify(agencies) }), '*')
}

export function onBuildingSelected(callback: (agencyId: string) => void, frame: () => HTMLIFrameElement | null) {
  const handler = (event: MessageEvent) => {
    if (event.source !== frame()?.contentWindow || typeof event.data !== 'string') return
    try {
      const message = JSON.parse(event.data) as { type?: string; agencyId?: string }
      if (message.type === 'building-selected' && message.agencyId) callback(message.agencyId)
    } catch { /* Ignore unrelated or malformed iframe messages. */ }
  }
  window.addEventListener('message', handler)
  return () => window.removeEventListener('message', handler)
}
