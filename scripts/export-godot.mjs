import { spawnSync } from 'node:child_process'
import { mkdirSync, rmSync, writeFileSync } from 'node:fs'
import { resolve } from 'node:path'

const output = resolve('public/godot/index.html')
const marker = resolve('public/godot/ready.txt')
rmSync(marker, { force: true })

const result = spawnSync('godot', [
  '--headless', '--path', 'godot-map', '--export-release', 'Web', output,
], { stdio: 'inherit' })

if (result.error) throw result.error
if (result.status !== 0) process.exit(result.status ?? 1)

mkdirSync('public/godot', { recursive: true })
writeFileSync(marker, 'Godot web export is present.\n')
