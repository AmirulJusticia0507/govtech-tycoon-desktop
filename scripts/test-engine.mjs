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
if (run.status !== 0) process.exit(run.status ?? 1)

const campaignCompile = spawnSync('em++', [
  'core-engine/tests/campaign_playtest.cpp', '-std=c++20', '-O2', '-sENVIRONMENT=node',
  '-o', 'core-engine/build-tests/campaign_playtest.cjs',
], { stdio: 'inherit', shell: process.platform === 'win32' })
if (campaignCompile.error) throw campaignCompile.error
if (campaignCompile.status !== 0) process.exit(campaignCompile.status ?? 1)

const campaignRun = spawnSync(process.execPath, ['core-engine/build-tests/campaign_playtest.cjs'], { stdio: 'inherit' })
if (campaignRun.error) throw campaignRun.error
process.exit(campaignRun.status ?? 1)
