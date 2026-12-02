import { mkdirSync } from 'node:fs'
import { spawnSync } from 'node:child_process'

mkdirSync('public/wasm', { recursive: true })
const result = spawnSync('em++', [
  'core-engine/src/main.cpp', '-std=c++20', '-O3',
  '-sMODULARIZE=1', '-sEXPORT_ES6=1', '-sEXPORT_NAME=createGovtechCore',
  '-sENVIRONMENT=worker', '-sALLOW_MEMORY_GROWTH=1',
  "-sEXPORTED_FUNCTIONS=['_main','_init_game','_set_seed','_step_tick','_dispatch_command','_get_state_json','_load_state']",
  "-sEXPORTED_RUNTIME_METHODS=['UTF8ToString','ccall']",
  '-o', 'public/wasm/govtech_core.js',
], { stdio: 'inherit', shell: process.platform === 'win32' })

if (result.error) throw result.error
if (result.status !== 0) process.exit(result.status ?? 1)
