/* logs.js — Real-time Log Viewer with SSE */

let es = null;
let paused = false;
let currentAgent = 'all';
let currentLevel = 'all';

function connectSSE() {
  if (es) { es.close(); es = null; }
  const url = currentAgent !== 'all' ? `/logs/stream?agent=${currentAgent}` : '/logs/stream';
  es = new EventSource(url);
  const feed = document.getElementById('log-feed');
  es.onmessage = (e) => {
    if (paused) return;
    try {
      const data = JSON.parse(e.data);
      if (data.ping) return;
      if (currentLevel !== 'all' && data.level !== currentLevel) return;
      appendLogLine(data);
    } catch (err) { appendRawLine(e.data); }
  };
  es.onerror = () => {
    appendRawLine('[SSE] Connection lost. Retrying...');
    setTimeout(connectSSE, 3000);
  };
}

function appendLogLine(data) {
  const feed = document.getElementById('log-feed');
  if (!feed) return;
  const div = document.createElement('div');
  div.className = `log-line ${data.level || 'info'}`;
  const ts = data.timestamp || new Date().toISOString();
  div.innerHTML = `<span class="timestamp">${ts}</span><span class="agent">${data.agent || '?'}</span><span class="level">${data.level || 'INFO'}</span><span class="msg">${escapeHtml(data.message || '')}</span>`;
  feed.appendChild(div);
  if (!paused) feed.scrollTop = feed.scrollHeight;
  trimLogFeed();
}

function appendRawLine(text) {
  const feed = document.getElementById('log-feed');
  if (!feed) return;
  const div = document.createElement('div');
  div.className = 'log-line raw';
  div.textContent = text;
  feed.appendChild(div);
  if (!paused) feed.scrollTop = feed.scrollHeight;
  trimLogFeed();
}

function trimLogFeed() {
  const feed = document.getElementById('log-feed');
  while (feed && feed.children.length > 1000) feed.removeChild(feed.firstChild);
}

function escapeHtml(s) {
  const d = document.createElement('div');
  d.textContent = s;
  return d.innerHTML;
}

function clearLogs() {
  const feed = document.getElementById('log-feed');
  if (feed) feed.innerHTML = '';
}

function downloadLogs() {
  const feed = document.getElementById('log-feed');
  if (!feed) return;
  const text = Array.from(feed.children).map(c => c.textContent).join('\n');
  const blob = new Blob([text], {type: 'text/plain'});
  const a = document.createElement('a');
  a.href = URL.createObjectURL(blob);
  a.download = `logs_${currentAgent}_${new Date().toISOString()}.txt`;
  a.click();
}

async function loadAgentSelector() {
  try {
    const r = await fetch('/logs/agents');
    const data = await r.json();
    const sel = document.getElementById('agent-select');
    if (!sel) return;
    sel.innerHTML = '<option value="all">Tous les agents</option>';
    for (const name of (data.logs || [])) {
      const opt = document.createElement('option');
      opt.value = name; opt.textContent = name;
      sel.appendChild(opt);
    }
  } catch (e) {}
}

document.addEventListener('DOMContentLoaded', () => {
  connectSSE();
  loadAgentSelector();
  document.getElementById('btn-pause')?.addEventListener('click', () => {
    paused = !paused;
    document.getElementById('btn-pause').textContent = paused ? '▶ Resume' : '⏸ Pause';
  });
  document.getElementById('btn-clear')?.addEventListener('click', clearLogs);
  document.getElementById('btn-download')?.addEventListener('click', downloadLogs);
  document.getElementById('agent-select')?.addEventListener('change', (e) => { currentAgent = e.target.value; connectSSE(); });
  document.getElementById('level-select')?.addEventListener('change', (e) => { currentLevel = e.target.value; });
});
