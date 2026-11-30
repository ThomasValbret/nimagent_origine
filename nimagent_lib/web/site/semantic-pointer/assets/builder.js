/* builder.js — Agent Workshop UI */
const PROVIDER_DEFAULTS = {
  openai:     { model: 'gpt-4o-mini',      baseUrl: 'https://api.openai.com/v1' },
  anthropic:  { model: 'claude-3-5-sonnet', baseUrl: 'https://api.anthropic.com/v1' },
  ollama:     { model: 'llama3.2',          baseUrl: 'http://localhost:11434' },
  lmstudio:   { model: 'local-model',       baseUrl: 'http://localhost:1234/v1' },
  llamacpp:   { model: 'local-model',       baseUrl: 'http://localhost:8080' },
  gemini:     { model: 'gemini-1.5-flash',  baseUrl: 'https://generativelanguage.googleapis.com/v1' }
};

let currentAgents = [];

async function loadAgentList() {
  try {
    const r = await fetch('/builder/agents');
    currentAgents = await r.json();
    const list = document.getElementById('agent-list');
    if (!list) return;
    list.innerHTML = '';
    if (currentAgents.length === 0) {
      list.innerHTML = '<li class="empty">Aucun agent</li>';
      return;
    }
    for (const a of currentAgents) {
      const li = document.createElement('li');
      li.className = 'agent-item';
      li.innerHTML = `<span class="name">${a.name}</span><span class="meta">${a.provider} · ${a.model}</span><span class="status ${a.status}">${a.status}</span>`;
      li.onclick = () => loadAgentConfig(a.name);
      list.appendChild(li);
    }
  } catch (e) { console.error('loadAgentList failed', e); }
}

function onProviderChange() {
  const prov = document.getElementById('provider').value;
  const defs = PROVIDER_DEFAULTS[prov] || {};
  if (defs.model && !document.getElementById('model').dataset.userEdited) {
    document.getElementById('model').value = defs.model;
  }
  if (defs.baseUrl) document.getElementById('baseUrl').value = defs.baseUrl;
  updatePreview();
}

function gatherConfig() {
  const tools = [];
  document.querySelectorAll('input[name="tools"]:checked').forEach(cb => tools.push(cb.value));
  const runtime = [];
  document.querySelectorAll('input[name="runtime"]:checked').forEach(cb => runtime.push(cb.value));
  return {
    name: document.getElementById('name').value,
    provider: document.getElementById('provider').value,
    model: document.getElementById('model').value,
    apiKey: document.getElementById('apiKey').value,
    baseUrl: document.getElementById('baseUrl').value,
    tools: tools,
    securityLevel: document.querySelector('input[name="securityLevel"]:checked')?.value || 'secStandard',
    runtime: runtime,
    maxSteps: parseInt(document.getElementById('maxSteps').value) || 10,
    systemPrompt: document.getElementById('systemPrompt').value,
    autoSave: document.getElementById('autoSave').checked,
    forceJson: document.getElementById('forceJson').checked,
    vision: document.getElementById('vision').checked
  };
}

function updatePreview() {
  const cfg = gatherConfig();
  const src = generateAgentSource(cfg);
  const pre = document.getElementById('preview-code');
  if (pre) pre.textContent = src;
}

function generateAgentSource(cfg) {
  let lines = ['import nimagent', `import nimagent/providers/${cfg.provider}`, ''];
  if (cfg.tools.includes('computer_control')) lines.push('import nimagent/tools/builtin/computer_control');
  if (cfg.tools.includes('calculator')) lines.push('import nimagent/tools/builtin/calculator');
  if (cfg.tools.includes('time')) lines.push('import nimagent/tools/builtin/time');
  if (cfg.tools.includes('workspace')) lines.push('import nimagent/tools/builtin/workspace');
  lines.push('');
  lines.push('proc main() {.async.} =');
  lines.push(`  let provider = new${capitalize(cfg.provider)}Provider(`);
  if (cfg.apiKey) lines.push(`    apiKey = "${cfg.apiKey}",`);
  lines.push(`    model = "${cfg.model}"`);
  lines.push('  )');
  lines.push(`  var agent = newAgent("${cfg.name}", provider)`);
  lines.push(`  agent.securityLevel = ${cfg.securityLevel}`);
  if (cfg.systemPrompt) lines.push(`  agent.setSystemPrompt("${cfg.systemPrompt.replace(/"/g, '\\"')}")`);
  if (cfg.maxSteps != 10) lines.push(`  agent.config.maxSteps = ${cfg.maxSteps}`);
  if (cfg.vision) lines.push('  agent.modalities.incl(modVision)');
  if (cfg.autoSave) lines.push('  agent.config.autoSaveMemory = true');
  if (cfg.forceJson) lines.push('  agent.forceJson = true');
  if (cfg.tools.length > 0) {
    lines.push('  # Register tools');
    for (const t of cfg.tools) lines.push(`  agent.tools.register(${t}Tool())`);
  }
  if (cfg.runtime.length > 0) {
    const feats = cfg.runtime.map(f => 'cfg' + capitalize(f)).join(', ');
    lines.push(`  agent.allowedRuntimeConfigs = {${feats}}`);
  }
  lines.push('  let response = await agent.chat("Hello!")');
  lines.push('  echo response');
  lines.push('');
  lines.push('waitFor main()');
  return lines.join('\n');
}

function capitalize(s) { return s[0].toUpperCase() + s.slice(1); }

async function createAgent() {
  const btn = document.getElementById('btn-create');
  const status = document.getElementById('compile-status');
  const out = document.getElementById('compile-output');
  const cfg = gatherConfig();
  if (!cfg.name) { alert('Nom requis'); return; }
  btn.disabled = true; btn.textContent = 'Compilation...';
  status.className = 'status compiling'; status.textContent = 'compiling';
  out.textContent = '';
  try {
    const r = await fetch('/builder/create', { method: 'POST', headers: {'Content-Type':'application/json'}, body: JSON.stringify(cfg) });
    const data = await r.json();
    out.textContent = data.compileOutput || '';
    if (data.status === 'compiled') {
      status.className = 'status success'; status.textContent = 'compiled';
      btn.textContent = 'Recompiler'; loadAgentList();
    } else {
      status.className = 'status error'; status.textContent = 'error';
      btn.textContent = 'Retry';
    }
  } catch (e) {
    status.className = 'status error'; status.textContent = 'network error';
    out.textContent = String(e);
  } finally { btn.disabled = false; }
}

async function loadAgentConfig(name) {
  const a = currentAgents.find(x => x.name === name);
  if (!a) return;
  document.getElementById('name').value = a.name;
  document.getElementById('provider').value = a.provider;
  document.getElementById('model').value = a.model;
  try {
    const cfg = JSON.parse(a.configJson || '{}');
    if (cfg.apiKey) document.getElementById('apiKey').value = cfg.apiKey;
    if (cfg.baseUrl) document.getElementById('baseUrl').value = cfg.baseUrl;
    if (cfg.systemPrompt) document.getElementById('systemPrompt').value = cfg.systemPrompt;
    if (cfg.maxSteps) document.getElementById('maxSteps').value = cfg.maxSteps;
    if (cfg.tools) document.querySelectorAll('input[name="tools"]').forEach(cb => { cb.checked = cfg.tools.includes(cb.value); });
    if (cfg.securityLevel) { const rb = document.querySelector(`input[name="securityLevel"][value="${cfg.securityLevel}"]`); if (rb) rb.checked = true; }
    if (cfg.runtime) document.querySelectorAll('input[name="runtime"]').forEach(cb => { cb.checked = cfg.runtime.includes(cb.value); });
    document.getElementById('autoSave').checked = !!cfg.autoSave;
    document.getElementById('forceJson').checked = !!cfg.forceJson;
    document.getElementById('vision').checked = !!cfg.vision;
  } catch (e) {}
  updatePreview();
}

async function deleteAgent() {
  const name = document.getElementById('name').value;
  if (!name || !confirm(`Supprimer ${name} ?`)) return;
  await fetch('/builder/delete', { method: 'POST', headers: {'Content-Type':'application/json'}, body: JSON.stringify({name}) });
  loadAgentList(); clearForm();
}

function clearForm() {
  document.querySelectorAll('input, textarea, select').forEach(el => {
    if (el.type === 'checkbox' || el.type === 'radio') el.checked = false;
    else el.value = '';
  });
  document.getElementById('maxSteps').value = '10';
  const rb = document.querySelector('input[name="securityLevel"][value="secStandard"]');
  if (rb) rb.checked = true;
  updatePreview();
}

document.addEventListener('DOMContentLoaded', () => {
  loadAgentList();
  const prov = document.getElementById('provider');
  if (prov) prov.addEventListener('change', onProviderChange);
  document.querySelectorAll('#builder-form input, #builder-form textarea, #builder-form select').forEach(el => {
    el.addEventListener('input', updatePreview);
    el.addEventListener('change', updatePreview);
  });
  const btnCreate = document.getElementById('btn-create');
  const btnDelete = document.getElementById('btn-delete');
  const btnClear = document.getElementById('btn-clear');
  if (btnCreate) btnCreate.addEventListener('click', createAgent);
  if (btnDelete) btnDelete.addEventListener('click', deleteAgent);
  if (btnClear) btnClear.addEventListener('click', clearForm);
  updatePreview();
});
