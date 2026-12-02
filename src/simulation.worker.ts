/// <reference lib="webworker" />
import type { GameState } from './types'

type Core = { _init_game: () => void; _step_tick: () => void; _get_state_json: () => number; ccall: <T>(name: string, returnType: string | null, argTypes: string[], args: string[]) => T; UTF8ToString: (ptr: number) => string }
type CoreFactory = (options: { locateFile: (file: string) => string }) => Promise<Core>

let core: Core | undefined
let pendingState = ''
const ctx = self as DedicatedWorkerGlobalScope

async function start() {
  try {
    const modulePath = '/wasm/govtech_core.js'
    const module = await import(/* @vite-ignore */ modulePath) as { default: CoreFactory }
    core = await module.default({ locateFile: (file) => `/wasm/${file}` })
    core._init_game()
    if (pendingState) core.ccall('load_state', null, ['string'], [pendingState])
    publish()
  } catch (error) {
    ctx.postMessage({ type: 'error', message: `Core C++/Wasm belum tersedia: ${String(error)}` })
  }
}

function publish() {
  if (!core) return
  const state = JSON.parse(core.UTF8ToString(core._get_state_json())) as GameState
  state.speed = 1
  ctx.postMessage({ type: 'state', state })
}

ctx.onmessage = ({ data }: MessageEvent<{ type: string; value?: string }>) => {
  if (data.type === 'restore' && data.value) {
    pendingState = data.value
    if (core) {
      core.ccall('load_state', null, ['string'], [data.value])
      publish()
    }
    return
  }
  if (!core) return
  if (data.type === 'tick') core._step_tick()
  if (data.type === 'command' && data.value) core.ccall('dispatch_command', null, ['string'], [data.value])
  publish()
}

void start()
