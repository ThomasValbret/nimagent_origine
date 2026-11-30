/* control.js — Agent Control Center Dashboard */

let refreshInterval = null;

async function loadDashboard() {
  try {
    const [agentsRes, healthRes, metricsRes] = await Promise.all([
      fetch('/control/agents'),
      fetch('/control/health'),
      fetch('/control/metrics')
    ]);
    const agents = await agentsRes.json();
    const health = await healthRes.json();
    const metrics = await metricsRes.json();
    renderAgents(agents);
    renderTopBar(health, metrics);
  } catch (e) { console.error('Dashboard load failed', e); }
}

function renderTopBar(health, metrics) {
  const bar = document.getElementById('top-bar');
  if (!bar) return;
  bar.innerHTML = `
    <div class="metric"><span class="label">Agents</span><span class="value">${metrics.agents_total || 0}</span></div>
    <div class="metric"><span class="label">Actifs</span><span class="value active">${health.agents || 0}</span></div>
    <div class="metric"><span class="label">Gateway</span><span class="value ${health.gateway === 'ok' ? 'success' : 'warning'}">${health.gateway}</span></div>
    <div class="metric"><span class="label">Utilisateurs</span><span class="value">${metrics.users || 0}</span></div>
  `;
}

function renderAgents(agents) {
  const grid = document.getElementById('agent-grid');
  if (!grid) return;
  grid.innerHTML = '';
  if (agents.length === 0) {
    grid.innerHTML = '<div class="empty-state">Aucun agent. <a href="/builder">Créer un agent</a></div>';
    return;
  }
  for (const a of agents) {
    const card = document.createElement('div');
    card.className = 'agent-card';
    card.innerHTML = `
      <div class="card-header">
        <h3>${a.name}</h3>
        <span class="badge ${a.status}">${a.status}</span>
      </div>
      <div class="card-body">
        <div class="field"><span class="label">Provider</span><span class="value">${a.provider}</span></div>
        <div class="field"><span class="label">Modèle</span><span class="value">${a.model}</span></div>
        <div class="field"><span class="label">Sécurité</span><span class="value">${a.securityLevel}</span></div>
      </div>
      <div class="card-actions">
        <button class="btn-start" data-name="${a.name}" ${a.status === 'running' ? 'disabled' : ''}>▶ Start</button>
        <button class="btn-stop" data-name="${a.name}" ${a.status !== 'running' ? 'disabled' : ''}>⏹ Stop</button>
        <button class="btn-pause" data-name="${a.name}" ${a.status !== 'running' ? 'disabled' : ''}>⏸ Pause</button>
        <a href="/logs?agent=${a.name}" class="btn-logs">📄 Logs</a>
        <a href="/builder?name=${a.name}" class="btn-edit">✏️ Edit</a>
      </div>
    `;
    grid.appendChild(card);
  }
  document.querySelectorAll('.btn-start').forEach(btn => btn.addEventListener('click', () => controlAgent(btn.dataset.name, 'start')));
  document.querySelectorAll('.btn-stop').forEach(btn => btn.addEventListener('click', () => controlAgent(btn.dataset.name, 'stop')));
  document.querySelectorAll('.btn-pause').forEach(btn => btn.addEventListener('click', () => controlAgent(btn.dataset.name, 'pause')));
}

async function controlAgent(name, action) {
  try {
    const r = await fetch(`/control/${action}/${name}`, { method: 'POST' });
    const data = await r.json();
    if (data.status === 'ok') loadDashboard();
    else alert(data.message || 'Erreur');
  } catch (e) { alert('Erreur réseau'); }
}

function startRefresh() {
  if (refreshInterval) clearInterval(refreshInterval);
  refreshInterval = setInterval(loadDashboard, 5000);
}

function stopRefresh() {
  if (refreshInterval) { clearInterval(refreshInterval); refreshInterval = null; }
}

document.addEventListener('DOMContentLoaded', () => {
  loadDashboard();
  startRefresh();
  document.getElementById('btn-refresh')?.addEventListener('click', loadDashboard);
  document.getElementById('btn-pause-refresh')?.addEventListener('click', () => {
    if (refreshInterval) { stopRefresh(); document.getElementById('btn-pause-refresh').textContent = '▶ Resume'; }
    else { startRefresh(); document.getElementById('btn-pause-refresh').textContent = '⏸ Pause'; }
  });
});
