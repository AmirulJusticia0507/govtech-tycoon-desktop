<script setup lang="ts">
import { computed, nextTick, onMounted, onUnmounted, ref, watch } from 'vue'
import { useGameStore } from './stores/game'
import { onBuildingSelected, updateCityState } from './bridge/godotBridge'
import './status.css'

const game = useGameStore()
const selectedId = ref('dukcapil')
const godotReady = ref(false)
const godotFrame = ref<HTMLIFrameElement | null>(null)
const settingsOpen = ref(false)
const settings = ref({ reduceEffects: false })
const selected = computed(() => game.agencies.find((agency) => agency.id === selectedId.value) ?? game.agencies[0]!)
const speedMs = computed(() => game.speed ? 1000 / game.speed : 0)
let timer: number | undefined
let stopSelection: (() => void) | undefined
let lastSpeed: 1 | 2 | 4 = 1
const money = (value: number) => new Intl.NumberFormat('id-ID', { style: 'currency', currency: 'IDR', maximumFractionDigits: 0 }).format(value)

function runTimer() {
  if (timer) window.clearInterval(timer)
  if (speedMs.value) timer = window.setInterval(() => game.tick(), speedMs.value)
}

watch(() => game.speed, runTimer)
watch(() => game.agencies, (agencies) => updateCityState(agencies, godotFrame.value), { deep: true })
function sendMapState() { updateCityState(game.agencies, godotFrame.value) }
function handleShortcut(event: KeyboardEvent) {
  if (event.target instanceof HTMLElement && ['INPUT', 'TEXTAREA', 'SELECT'].includes(event.target.tagName)) return
  if (event.code === 'Space') {
    event.preventDefault()
    if (game.speed) { lastSpeed = game.speed; game.setSpeed(0) } else game.setSpeed(lastSpeed)
  } else if (event.key === '1') game.setSpeed(1)
  else if (event.key === '2') game.setSpeed(2)
  else if (event.key === '3') game.setSpeed(4)
  else if (event.key.toLowerCase() === 'o') settingsOpen.value = !settingsOpen.value
}
watch(settings, (value) => localStorage.setItem('govtech-settings', JSON.stringify(value)), { deep: true })
onMounted(async () => {
  try {
    const savedSettings = localStorage.getItem('govtech-settings')
    if (savedSettings) settings.value = { ...settings.value, ...JSON.parse(savedSettings) }
  } catch { localStorage.removeItem('govtech-settings') }
  game.startEngine()
  void game.load().catch(() => {})
  stopSelection = onBuildingSelected((id) => { selectedId.value = id }, () => godotFrame.value)
  window.addEventListener('keydown', handleShortcut)
  runTimer()
  try { godotReady.value = (await fetch('/godot/ready.txt', { cache: 'no-store' })).ok } catch { godotReady.value = false }
  await nextTick()
  sendMapState()
})
onUnmounted(() => { if (timer) window.clearInterval(timer); stopSelection?.(); window.removeEventListener('keydown', handleShortcut); game.stopEngine() })
</script>

<template>
  <main class="command-center" :class="{ 'reduced-effects': settings.reduceEffects }">
    <section class="map" aria-label="Peta kota">
      <div class="map-grid"></div>
      <iframe v-if="godotReady" ref="godotFrame" class="godot-frame" src="/godot/index.html" title="Peta kota Godot" @load="sendMapState"></iframe>
      <svg v-if="!godotReady" class="links" viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true">
        <line v-for="agency in game.agencies.filter(a => a.integrated)" :key="agency.id" x1="50" y1="50" :x2="agency.x" :y2="agency.y" />
      </svg>
      <template v-if="!godotReady">
        <button v-for="agency in game.agencies" :key="agency.id" class="building" :class="{ active: selectedId === agency.id, hot: agency.demand > agency.capacity }" :style="{ left: `${agency.x}%`, top: `${agency.y}%` }" @click="selectedId = agency.id">
          <span>{{ agency.short }}</span><small>{{ agency.name }}</small>
        </button>
      </template>
      <div class="map-title"><span class="live-dot"></span> KOTA NUSANTARA <small>NETWORK MAP · HARI {{ game.day }}</small></div>
      <div v-if="game.engineStatus !== 'ready'" class="engine-status">{{ game.engineStatus === 'loading' ? 'Memuat core simulasi C++…' : game.engineError }}</div>
      <div class="map-legend"><span><i class="good"></i>Terintegrasi</span><span><i class="warn"></i>Perlu perhatian</span></div>
    </section>

    <header class="topbar">
      <div class="brand"><div class="brand-mark">GT</div><div><strong>GOVTECH <em>TYCOON</em></strong><small>CITY OPERATIONS CENTER</small></div></div>
      <div class="metric"><small>ANGGARAN KOTA</small><strong>{{ money(game.budget) }}</strong></div>
      <div class="metric"><small>KEPUASAN PUBLIK</small><strong :class="game.satisfaction < 50 ? 'critical' : 'healthy'">{{ game.satisfaction.toFixed(0) }}<i>%</i></strong></div>
      <div class="metric"><small>ARUS KAS HARIAN</small><strong class="negative">−{{ money(game.agencies.reduce((sum, a) => sum + a.servers * 2_500_000 + a.staff * 1_200_000, 0) * (game.cloudResearch ? 0.8 : 1)) }}</strong></div>
      <div class="clock">HARI {{ String(game.day).padStart(3, '0') }}<small>KUARTAL {{ Math.floor((game.day - 1) / 90) + 1 }}</small></div>
      <div class="speed-controls"><button v-for="speed in [0, 1, 2, 4] as const" :key="speed" :class="{ selected: game.speed === speed }" @click="game.setSpeed(speed)">{{ speed === 0 ? 'Ⅱ' : `${speed}×` }}</button></div>
      <button class="settings-toggle" title="Pengaturan (O)" @click="settingsOpen = true">⚙</button>
    </header>

    <aside class="panel right-panel">
      <div class="panel-heading"><div><small>OPERASI KOTA</small><h1>Live monitor</h1></div><span class="live-pill"><i></i> LIVE</span></div>
      <section class="panel-section">
        <div class="section-title">INSIDEN AKTIF <span>{{ game.incidents.length }}</span></div>
        <div v-if="game.incidents.length" class="incident-list">
          <article v-for="incident in game.incidents" :key="incident.id" class="incident-card"><i class="warning-icon">!</i><div><strong>{{ incident.title }}</strong><small>Memerlukan penanganan</small></div><button aria-label="Selesaikan insiden" @click="game.resolveIncident(incident.id)">✓</button></article>
        </div>
        <p v-else class="empty-state">Tidak ada insiden. Sistem beroperasi normal.</p>
      </section>
      <section class="panel-section ticket-section">
        <div class="section-title">TIKET WARGA <span>{{ game.tickets.length }}</span></div>
        <article v-for="ticket in game.tickets" :key="ticket.id" class="ticket"><div class="ticket-age">{{ String(ticket.age).padStart(2, '0') }}<small>HARI</small></div><div class="ticket-copy"><strong>{{ ticket.title }}</strong><small>{{ game.agencies.find(a => a.id === ticket.agencyId)?.name }}</small></div><button aria-label="Selesaikan tiket" @click="game.resolveTicket(ticket.id)">✓</button></article>
        <p v-if="!game.tickets.length" class="empty-state">Semua tiket sudah ditangani.</p>
      </section>
      <section class="panel-section agency-section">
        <div class="section-title">INSTANSI <span>{{ game.agencies.length }}</span></div>
        <button v-for="agency in game.agencies" :key="agency.id" class="agency-row" :class="{ chosen: selectedId === agency.id }" @click="selectedId = agency.id"><i :class="agency.integrated ? 'good' : 'warn'"></i><span>{{ agency.name }}</span><small>{{ Math.round(agency.demand / agency.capacity * 100) }}%</small></button>
      </section>
      <div class="save-actions"><button @click="game.save()">SIMPAN</button><button @click="game.load()">MUAT</button><span>TERSIMPAN LOKAL</span></div>
    </aside>

    <aside class="panel detail-panel">
      <div class="detail-label">PROFIL INSTANSI <span>● ONLINE</span></div>
      <h2>{{ selected.name }}</h2>
      <div class="load-label"><span>BEBAN LAYANAN</span><strong>{{ Math.round(selected.demand / selected.capacity * 100) }}%</strong></div>
      <div class="meter"><i :style="{ width: `${Math.min(100, selected.demand / selected.capacity * 100)}%` }"></i></div>
      <div class="capacity"><span>{{ selected.demand }} req/s</span><span>KAPASITAS {{ selected.capacity }}</span></div>
      <div class="capacity"><span>SERVER {{ selected.servers }} · TEKNISI {{ selected.staff }}</span><span></span></div>
      <div class="detail-actions"><button v-if="!selected.integrated" @click="game.integrate(selected.id)">+ INTEGRASIKAN · Rp150 jt</button><button @click="game.addServer(selected.id)">+ SERVER · Rp250 jt</button><button @click="game.hireTechnician(selected.id)">+ TEKNISI · Rp60 jt</button></div>
      <div class="connected"><i :class="selected.integrated ? 'good' : 'warn'"></i>{{ selected.integrated ? 'Terhubung ke Data Hub' : 'Belum terintegrasi' }}</div>
    </aside>

    <footer class="bottom-bar"><span><i class="good"></i> SIMULASI AKTIF</span><span>SERVER {{ game.agencies.reduce((sum, a) => sum + a.servers, 0) }} NODE</span><button v-if="!game.cloudResearch" class="research-button" @click="game.researchCloud()">⬡ <small>RISET AUTOSCALING · Rp500 jt</small></button><span v-else class="research-active">CLOUD TIER 1</span><button @click="game.save()">↧ <small>SIMPAN PERMAINAN</small></button></footer>

    <div v-if="settingsOpen" class="settings-backdrop" @click.self="settingsOpen = false">
      <section class="settings-dialog" role="dialog" aria-modal="true" aria-labelledby="settings-title">
        <div class="panel-heading"><div><small>PREFERENSI DESKTOP</small><h1 id="settings-title">Grafis & performa</h1></div><button class="settings-close" aria-label="Tutup pengaturan" @click="settingsOpen = false">×</button></div>
        <label class="setting-row"><span><strong>Kurangi efek visual</strong><small>Kurangi efek peta untuk perangkat yang lebih lambat.</small></span><input v-model="settings.reduceEffects" type="checkbox"></label>
        <div class="setting-note">Pengaturan tersimpan lokal. Gunakan <kbd>O</kbd> untuk membuka panel ini.</div>
        <button class="settings-done" @click="settingsOpen = false">SELESAI</button>
      </section>
    </div>
  </main>
</template>
