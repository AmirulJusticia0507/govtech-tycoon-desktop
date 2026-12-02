import { mkdirSync } from 'node:fs'
import { spawnSync } from 'node:child_process'

mkdirSync('core-engine/build-tests', { recursive: true })
const compile = spawnSync('em++', [
  'core-engine/tests/self_test.cpp', '-std=c++20', '-O2', '-sENVIRONMENT=node',
  '-o', 'core-engine/build-tests/govtech_core_self_test.cjs',
], { stdio: 'inherit', shell: process.platform === 'win32' })

if (compile.error) throw compile.error
if (compile.status !== 0) process.exit(compile.status ?? 1)

const run = spawnSync(process.execPath, ['core-engine/build-tests/govtech_core_self_test.cjs'], { stdio: 'inherit' })
if (run.error) throw run.error
process.exit(run.status ?? 1)
