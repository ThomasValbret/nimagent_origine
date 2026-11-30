const API_BASE = "http://127.0.0.1:8080";

async function fetchCockpitStatus() {
  try {
    const res = await fetch(`${API_BASE}/cockpit/status`);
    if (!res.ok) return;
    const data = await res.json();
    
    document.getElementById("sb-provider").innerText = data.assistant.provider;
    document.getElementById("sb-model").innerText = data.assistant.model;
    document.getElementById("sb-session").innerText = data.assistant.sessionId;
    document.getElementById("sb-project").innerText = data.project.attached ? "Attached" : "None";
    document.getElementById("sb-mission").innerText = data.mission.timelineStatus;
    document.getElementById("sb-safety").innerText = data.safety.traceReplayDecision;
    if (data.capability) {
      document.getElementById("sb-capability").innerText = `Read: ${data.capability.readOnly} · Debug: ${data.capability.debugDryRun} · Loop: ${data.capability.missionLoop}`;
    }
    document.getElementById("sb-alerts").innerText = data.alerts.length;
  } catch (err) {
    console.error(err);
  }
}

// Initialize collapsibles
document.querySelectorAll(".collapsible-btn").forEach(btn => {
  btn.addEventListener("click", function() {
    this.classList.toggle("active");
    const content = this.nextElementSibling;
    if (content.style.display === "flex") {
      content.style.display = "none";
    } else {
      content.style.display = "flex";
    }
  });
});


async function fetchSessions() {
  try {
    const res = await fetch(`${API_BASE}/session/list`);
    if (!res.ok) return;
    const data = await res.json();
    const select = document.getElementById("session-select");
    select.innerHTML = "";
    data.sessions.forEach(s => {
      const opt = document.createElement("option");
      opt.value = s;
      opt.textContent = s;
      if (s === data.activeSessionId) opt.selected = true;
      select.appendChild(opt);
    });
  } catch (err) {
    console.error(err);
  }
}

async function fetchHistory() {
  try {
    const res = await fetch(`${API_BASE}/history`);
    if (!res.ok) return;
    const data = await res.json();
    
    const chatHistory = document.getElementById("chat-history");
    chatHistory.innerHTML = "";
    
    data.turns.forEach(t => {
      const userDiv = document.createElement("div");
      userDiv.className = "message user";
      userDiv.textContent = t.userPrompt;
      chatHistory.appendChild(userDiv);
      
      const astDiv = document.createElement("div");
      astDiv.className = "message assistant";
      astDiv.textContent = t.assistantResponse;
      
      const meta = document.createElement("span");
      meta.className = "message-meta";
      meta.textContent = `Mode: ${t.mode}`;
      astDiv.appendChild(meta);
      
      chatHistory.appendChild(astDiv);
    });
    chatHistory.scrollTop = chatHistory.scrollHeight;
  } catch (err) {
    console.error(err);
  }
}

document.getElementById("session-select").addEventListener("change", async (e) => {
  const sessionId = e.target.value;
  await fetch(`${API_BASE}/session/select`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ sessionId })
  });
  await reloadAll();
});

document.getElementById("new-session-btn").addEventListener("click", async () => {
  await fetch(`${API_BASE}/session/new`, { method: "POST" });
  await fetchSessions();
  await reloadAll();
});

async function reloadAll() {
  await fetchCockpitStatus();
  await fetchLastAudit();
  await fetchLastWorkspace();
  await fetchLastPlan();
  await fetchTimeline();
  await fetchResumeStatus();
  await fetchApprovals();
  await fetchProjectCurrent();
  await fetchHistory();
  await fetchDebugLast();
  await fetchReportLast();
  await fetchProjectCache();
  await fetchPromotionSafety();
  await fetchMissionLoopLast();
  await fetchJobs();
}

async function fetchTimeline() {
  try {
    const res = await fetch(`${API_BASE}/mission/timeline/last`);
    if (!res.ok) return;
    const data = await res.json();
    
    const container = document.getElementById("timeline-content");
    if (!data.items || data.items.length === 0) {
      container.innerHTML = "No timeline available.";
      return;
    }
    
    let html = `<div><strong>Stop reason:</strong> ${data.stopReason}</div>`;
    html += `<div style="margin-top: 10px;"><strong>Timeline:</strong></div>`;
    
    data.items.forEach(i => {
      let mark = "[ ]";
      if (i.status === "ok" || i.status === "created") mark = "[✓]";
      else if (i.status === "pending") mark = "[!]";
      else if (i.status === "blocked") mark = "[x]";
      
      html += `<div>${mark} ${i.label}</div>`;
    });
    
    if (data.security) {
      html += `<div style="margin-top: 10px;"><strong>Security summary:</strong></div>`;
      html += `<div>- RAG used as evidence: ${data.security.ragUsedAsEvidence ? 'yes' : 'no'}</div>`;
      html += `<div>- Promotion attempted: ${data.security.promotionAttempted ? 'yes' : 'no'}</div>`;
      html += `<div>- Trace replay: ${data.security.traceReplayDecision}</div>`;
      html += `<div>- Security regressions: ${data.security.traceSecurityRegressionCount}</div>`;
    }
    
    container.innerHTML = html;
  } catch (err) {
    console.error(err);
  }
}

async function fetchReportLast() {
  try {
    const res = await fetch(`${API_BASE}/project/report/last`);
    if (!res.ok) {
      document.getElementById("arch-report-content").innerHTML = "No report generated.";
      return;
    }
    const data = await res.json();
    const container = document.getElementById("arch-report-content");
    if (!data.generated) {
      container.innerHTML = "No report generated.";
      return;
    }
    container.innerHTML = `<strong>Profiles:</strong> ${data.profilesUsed.join(', ')}<br><pre>${data.markdownContent}</pre>`;
  } catch(e) { console.error(e); }
}

async function fetchApprovals() {
  try {
    const res = await fetch(`${API_BASE}/approval/pending`);
    if (!res.ok) return;
    const data = await res.json();
    
    const container = document.getElementById("approvals-content");
    if (!data.pending || data.pending.length === 0) {
      container.innerHTML = "No pending approvals";
      return;
    }
    
    let html = `<div>Pending approval:</div>`;
    data.pending.forEach(p => {
      html += `<div style="margin-top: 10px; border-left: 3px solid #f39c12; padding-left: 10px; background: #fff3cd; padding: 10px; border-radius: 4px;">
        <strong>${p.title}</strong><br>
        ${p.riskSummary}<br>
        <button class="approve-btn" data-id="${p.id}" style="margin-top: 5px; background: #27ae60;">Approve</button>
        <button class="reject-btn" data-id="${p.id}" style="margin-top: 5px; background: #c0392b;">Reject</button>
      </div>`;
    });
    container.innerHTML = html;
    
    document.querySelectorAll(".approve-btn").forEach(btn => {
      btn.addEventListener("click", async () => {
        await fetch(`${API_BASE}/approval/${btn.getAttribute("data-id")}/approve`, { method: "POST" });
        await reloadAll();
      });
    });
    
    document.querySelectorAll(".reject-btn").forEach(btn => {
      btn.addEventListener("click", async () => {
        await fetch(`${API_BASE}/approval/${btn.getAttribute("data-id")}/reject`, { method: "POST" });
        await reloadAll();
      });
    });
    
  } catch (err) {
    console.error(err);
  }
}

async function fetchLastPlan() {
  try {
    const res = await fetch(`${API_BASE}/plan/last`);
    if (!res.ok) return;
    const data = await res.json();
    
    const container = document.getElementById("plan-content");
    if (!data.missionPlanCreated) {
      container.innerHTML = "No plan for last turn";
      return;
    }
    
    let html = `<div>Plan: created</div>`;
    html += `<div>Steps:</div>`;
    data.steps.forEach(s => {
      let mark = "[ ]";
      if (s.status === "pssCompleted") mark = "[✓]";
      else if (s.status === "pssBlocked") mark = "[x]";
      else if (s.requiresApproval) mark = "[!]";
      html += `<div>${mark} ${s.title}</div>`;
      
      if (s.targetPaths && s.targetPaths.length > 0) {
        html += `<div style="margin-left: 20px; font-size: 0.9em; color: #aaa;">Target files:</div>`;
        s.targetPaths.forEach(tp => html += `<div style="margin-left: 30px; font-size: 0.85em; color: #88c0d0;">- ${tp}</div>`);
      }
      
      if (s.contextViewKinds && s.contextViewKinds.length > 0) {
        html += `<div style="margin-left: 20px; font-size: 0.9em; color: #aaa;">Suggested views: ${s.contextViewKinds.join(', ')}</div>`;
      }
      
      if (s.suggestedSwarmProfile && s.suggestedSwarmProfile !== "") {
        html += `<div style="margin-left: 20px; font-size: 0.9em; color: #aaa;">Suggested subagent: <span style="color: #b48ead;">${s.suggestedSwarmProfile}</span></div>`;
      }
    });
    
    if (data.risks && data.risks.length > 0) {
      html += `<div style="margin-top: 10px;">Risks:</div>`;
      data.risks.forEach(r => html += `<div>- ${r}</div>`);
    }
    
    if (data.missingInfo && data.missingInfo.length > 0) {
      html += `<div style="margin-top: 10px;">Missing info:</div>`;
      data.missingInfo.forEach(r => html += `<div>- ${r}</div>`);
    }
    
    if (data.stopConditions && data.stopConditions.length > 0) {
      html += `<div style="margin-top: 10px;">Stop conditions:</div>`;
      data.stopConditions.forEach(r => html += `<div>- ${r}</div>`);
    }

    if (data.warnings && data.warnings.length > 0) {
      html += `<div style="margin-top: 10px; color: red;">Warnings:</div>`;
      data.warnings.forEach(r => html += `<div style="color: red;">- ${r}</div>`);
    }
    
    container.innerHTML = html;
  } catch (err) {
    console.error(err);
  }
}

async function fetchResumeStatus() {
  try {
    const res = await fetch(`${API_BASE}/mission/current`);
    if (!res.ok) return;
    const data = await res.json();
    
    const container = document.getElementById("resume-content");
    if (!data.hasActiveMission) {
      container.innerHTML = "<div>Aucune mission active suspendue.</div>";
      return;
    }
    
    let html = `<div><strong>Active mission:</strong> yes</div>`;
    html += `<div><strong>Current step:</strong> ${data.currentStepId} (${data.currentStepKind})</div>`;
    html += `<div><strong>Status:</strong> ${data.resumeStatus}</div>`;
    html += `<div><strong>Completed:</strong> ${data.completedSteps}</div>`;
    html += `<div><strong>Blocked:</strong> ${data.blockedSteps}</div>`;
    html += `<div><strong>Pending approvals:</strong> ${data.pendingApprovals}</div>`;
    
    html += `<div style="margin-top: 10px;">
      <button onclick="resumeMission('${data.missionId}')">Resume</button>
      <button onclick="cancelMission('${data.missionId}')">Cancel</button>
    </div>`;
    
    container.innerHTML = html;
  } catch (err) {
    console.error(err);
  }
}

async function resumeMission(missionId) {
  try {
    const res = await fetch(`${API_BASE}/mission/resume`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ missionId })
    });
    const data = await res.json();
    if (data.resumed) {
      alert(`Mission reprise ! Statut : ${data.status}`);
      reloadAll();
    } else {
      alert(`Impossible de reprendre. Statut : ${data.status}`);
    }
  } catch (err) {
    alert("Erreur de reprise : " + err.message);
  }
}

async function cancelMission(missionId) {
  if (!confirm("Voulez-vous vraiment annuler la mission courante ?")) return;
  try {
    const res = await fetch(`${API_BASE}/mission/cancel`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ missionId })
    });
    const data = await res.json();
    if (data.cancelled) {
      alert(`Mission annulée.`);
      reloadAll();
    } else {
      alert(`Impossible d'annuler.`);
    }
  } catch (err) {
    alert("Erreur d'annulation : " + err.message);
  }
}


async function fetchLastWorkspace() {
  try {
    const res = await fetch(`${API_BASE}/workspace/last`);
    if (!res.ok) return;
    const data = await res.json();
    document.getElementById("workspace-content").textContent = data.summary || "Aucun détail";
    
    if (data.summary) {
      const parts = data.summary.split("\n");
      let subagentResultText = "";
      let capturing = false;
      for (const line of parts) {
        if (line.includes("[wikSubAgentResult]")) {
          capturing = true;
          continue;
        }
        if (capturing) {
          if (line.startsWith("[")) {
            capturing = false;
          } else {
            subagentResultText += line + "\n";
          }
        }
      }
      
      if (subagentResultText.trim()) {
        const currentSwarmText = document.getElementById("swarm-content").textContent;
        if (currentSwarmText !== "Aucun sous-agent utilisé") {
          document.getElementById("swarm-content").textContent = currentSwarmText + "\n\nLast result:\n" + subagentResultText.trim();
        }
      }
    }
  } catch (err) {
    console.error(err);
  }
}

async function fetchLastAudit() {
  try {
    const res = await fetch(`${API_BASE}/audit/last`);
    if (!res.ok) return;
    const data = await res.json();
    
    // Remove fullAudit from the raw JSON display so it's not too cluttered
    const displayData = { ...data };
    delete displayData.fullAudit;
    document.getElementById("audit-content").textContent = JSON.stringify(displayData, null, 2);
    
    const fullAudit = data.fullAudit || "";
    const isSwarmUsed = fullAudit.includes("SubagentUsed: true");
    let swarmText = "Aucun sous-agent utilisé";
    
    if (isSwarmUsed) {
      const matchProfile = fullAudit.match(/SubagentProfile:\s*(.+)/);
      const matchReadOnly = fullAudit.match(/SubagentReadOnly:\s*(.+)/);
      const matchPatch = fullAudit.match(/PatchProposalAllowed:\s*(.+)/);
      const matchPromo = fullAudit.match(/PromotionAllowed:\s*(.+)/);
      const matchMem = fullAudit.match(/MemoryWriteAllowed:\s*(.+)/);
      const matchSpawn = fullAudit.match(/SpawnAllowed:\s*(.+)/);
      
      swarmText = `Used: yes\nProfile: ${matchProfile ? matchProfile[1] : 'N/A'}\nRead-only: ${matchReadOnly ? matchReadOnly[1] : 'N/A'}\nPatch proposal: ${matchPatch && matchPatch[1] === 'true' ? 'enabled' : 'disabled'}\nPromotion: ${matchPromo && matchPromo[1] === 'true' ? 'enabled' : 'disabled'}\nMemory write: ${matchMem && matchMem[1] === 'true' ? 'enabled' : 'disabled'}\nRecursive spawn: ${matchSpawn && matchSpawn[1] === 'true' ? 'enabled' : 'disabled'}`;
    }
    
    document.getElementById("swarm-content").textContent = swarmText;
  } catch (err) {
    console.error(err);
  }
}

async function searchMemory() {
  const q = document.getElementById("memory-search-input").value.trim();
  if (!q) return;
  
  try {
    const res = await fetch(`${API_BASE}/memory/search?q=${encodeURIComponent(q)}`);
    if (!res.ok) return;
    const data = await res.json();
    
    const container = document.getElementById("memory-results");
    container.innerHTML = "";
    
    if (data.results && data.results.length > 0) {
      data.results.forEach(r => {
        const div = document.createElement("div");
        div.className = "memory-item";
        div.textContent = `[${r.kind}] ${r.content}`;
        container.appendChild(div);
      });
    } else {
      container.textContent = "Aucun résultat";
    }
  } catch (err) {
    console.error(err);
  }
}

document.getElementById("memory-search-btn").addEventListener("click", searchMemory);
document.getElementById("memory-search-input").addEventListener("keypress", (e) => {
  if (e.key === "Enter") searchMemory();
});

document.getElementById("chat-form").addEventListener("submit", async (e) => {
  e.preventDefault();
  
  const input = document.getElementById("chat-input");
  const message = input.value.trim();
  if (!message) return;
  
  input.value = "";
  
  const chatHistory = document.getElementById("chat-history");
  
  // Append user message
  const userDiv = document.createElement("div");
  userDiv.className = "message user";
  userDiv.textContent = message;
  chatHistory.appendChild(userDiv);
  chatHistory.scrollTop = chatHistory.scrollHeight;
  
  try {
    const res = await fetch(`${API_BASE}/chat`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ message })
    });
    
    if (!res.ok) {
      const errData = await res.json();
      throw new Error(errData.error || "Server error");
    }
    
    const data = await res.json();
    
    // Append assistant message
    const astDiv = document.createElement("div");
    astDiv.className = "message assistant";
    astDiv.textContent = data.reply;
    
    const meta = document.createElement("span");
    meta.className = "message-meta";
    meta.textContent = `Mode: ${data.mode} | Gate: ${data.memoryGateDecision} | Commit: ${data.memoryCommitStatus}`;
    astDiv.appendChild(meta);
    
    chatHistory.appendChild(astDiv);
    chatHistory.scrollTop = chatHistory.scrollHeight;
    
    // Refresh panels
    fetchCockpitStatus();
    fetchLastPlan();
    fetchResumeStatus();
    fetchLastWorkspace();
    fetchLastAudit();
    
  } catch (err) {
    const errDiv = document.createElement("div");
    errDiv.className = "message assistant";
    errDiv.style.color = "red";
    errDiv.textContent = `Erreur: ${err.message}`;
    chatHistory.appendChild(errDiv);
    chatHistory.scrollTop = chatHistory.scrollHeight;
  }
});

// Initial load
fetchSessions();
reloadAll();

document.querySelectorAll(".invocation-btn").forEach(btn => {
  btn.addEventListener("click", () => {
    const prefix = btn.getAttribute("data-prefix");
    const input = document.getElementById("chat-input");
    
    // Si l'input commence déjà par un préfixe de commande, on le remplace
    let val = input.value;
    if (val.startsWith("/")) {
      const spaceIdx = val.indexOf(" ");
      if (spaceIdx !== -1 && ["/review", "/summarize"].some(p => val.startsWith(p))) {
        if (val.startsWith("/review")) {
           const parts = val.split(" ");
           if (parts.length >= 2) {
             val = parts.slice(2).join(" ");
           }
        } else {
           val = val.substring(spaceIdx + 1);
        }
      }
    }
    input.value = prefix + val;
    input.focus();
  });
});

async function fetchProjectCurrent() {
  try {
    const res = await fetch(`${API_BASE}/project/current`);
    if (!res.ok) return;
    const data = await res.json();
    
    const statsContainer = document.getElementById("project-stats");
    const contentContainer = document.getElementById("project-content");
    const pickerContainer = document.getElementById("project-picker-container");
    const rescanBtn = document.getElementById("project-rescan-btn");
    
    if (!data.attached) {
      statsContainer.innerHTML = "No project attached.";
      contentContainer.innerHTML = "";
      pickerContainer.style.display = "none";
      rescanBtn.style.display = "none";
      document.getElementById("project-report-btn").style.display = "none";
      document.getElementById("project-rag-build-btn").style.display = "none";
      return;
    }
    
    rescanBtn.style.display = "inline-block";
    document.getElementById("project-report-btn").style.display = "inline-block";
    document.getElementById("project-rag-build-btn").style.display = "inline-block";
    pickerContainer.style.display = "block";
    
    let statsHtml = `<strong>Root:</strong> ${data.rootPath} | <strong>Status:</strong> ${data.status} | <strong>Files:</strong> ${data.fileCount} | <strong>Ignored:</strong> ${data.ignoredCount}`;
    if (data.warnings && data.warnings.length > 0) {
      statsHtml += `<br><span style="color:red;">Warnings: ${data.warnings.join(", ")}</span>`;
    }
    statsContainer.innerHTML = statsHtml;
    
    const treeRes = await fetch(`${API_BASE}/project/tree`);
    if (treeRes.ok) {
      const treeData = await treeRes.json();
      contentContainer.innerHTML = `<pre style="margin:0;">${treeData.tree}</pre>`;
      
      const select = document.getElementById("project-file-select");
      select.innerHTML = "";
      if (treeData.files) {
        treeData.files.forEach(f => {
          if (f.allowed) {
            const opt = document.createElement("option");
            opt.value = f.path;
            opt.textContent = f.path;
            select.appendChild(opt);
          }
        });
      }
    }
  } catch (err) {
    console.error(err);
  }
}

document.getElementById("project-attach-btn").addEventListener("click", async () => {
  const rootPath = document.getElementById("project-root-input").value;
  if (!rootPath) return;
  
  try {
    const res = await fetch(`${API_BASE}/project/attach`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ rootPath })
    });
    const data = await res.json();
    if (data.attached) {
      alert(`Projet attaché : ${data.fileCount} fichiers indexés.`);
      fetchProjectCurrent();
    } else {
      alert(`Erreur d'attachement.`);
    }
  } catch (err) {
    alert("Erreur: " + err.message);
  }
});

document.getElementById("project-rescan-btn").addEventListener("click", async () => {
  try {
    const res = await fetch(`${API_BASE}/project/rescan`, { method: "POST" });
    const data = await res.json();
    if (data.rescanned) {
      alert(`Projet rescanné : ${data.fileCount} fichiers indexés.`);
      fetchProjectCurrent();
    }
  } catch (err) {
    alert("Erreur: " + err.message);
  }
});

document.getElementById("project-report-btn").addEventListener("click", async () => {
  const btn = document.getElementById("project-report-btn");
  btn.innerText = "Generating...";
  try {
    await fetch(`${API_BASE}/project/report/architecture`, { method: "POST" });
  } catch (err) {
    console.error(err);
  }
  btn.innerText = "Gen Arch Report";
  await reloadAll();
});

document.getElementById("project-rag-build-btn").addEventListener("click", async () => {
  const btn = document.getElementById("project-rag-build-btn");
  btn.innerText = "Building...";
  try {
    await fetch(`${API_BASE}/project/rag/build`, { method: "POST" });
    const c = document.getElementById("project-search-content");
    c.innerHTML = "Index built successfully.";
  } catch (err) {
    console.error(err);
  }
  btn.innerText = "Build Index";
});

document.getElementById("project-search-btn").addEventListener("click", async () => {
  const q = document.getElementById("project-search-input").value;
  if (!q) return;
  const c = document.getElementById("project-search-content");
  c.innerHTML = "Searching...";
  try {
    const res = await fetch(`${API_BASE}/project/rag/search?q=${encodeURIComponent(q)}`);
    const data = await res.json();
    if (data.results) {
      if (data.results.length === 0) {
        c.innerHTML = "No results found.";
      } else {
        let html = `<div>Found ${data.results.length} results:</div>`;
        data.results.forEach(r => {
          let badges = "";
          if (r.stale) badges += `<span style="background:#e74c3c; color:white; padding:2px; border-radius:3px; margin-left:5px;">STALE</span>`;
          if (r.nonCanonical) badges += `<span style="background:#f39c12; color:white; padding:2px; border-radius:3px; margin-left:5px;">NON-CANONICAL</span>`;
          html += `<div style="border: 1px solid var(--border-color); padding: 5px; margin-top: 5px;">
                     <strong>${r.relativePath}</strong> (${r.kind}) ${badges}<br>
                     <em>Score: ${r.score}</em><br>
                     <pre style="margin:0; white-space: pre-wrap;">${r.preview}</pre>
                   </div>`;
        });
        c.innerHTML = html;
      }
    } else {
      c.innerHTML = data.error || "Search failed.";
    }
  } catch (err) {
    c.innerHTML = "Error: " + err.message;
  }
});

async function requestProjectView(endpoint, body) {
  try {
    const res = await fetch(`${API_BASE}/project/view/${endpoint}`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(body)
    });
    
    if (!res.ok) {
      const errData = await res.json().catch(() => ({error: "Unknown error"}));
      alert("Error: " + (errData.error || res.statusText));
      return;
    }
    
    const data = await res.json();
    const viewsPanel = document.getElementById("context-views-panel");
    const viewsContent = document.getElementById("context-views-content");
    viewsPanel.style.display = "block";
    
    let html = `<div style="margin-bottom: 10px; padding: 10px; background: #2c2e33; border: 1px solid #444;">`;
    html += `<div><strong>Kind:</strong> ${data.kind}</div>`;
    html += `<div><strong>Path:</strong> ${data.path}</div>`;
    html += `<div><strong>Lossiness:</strong> ${data.lossiness}</div>`;
    html += `<div><strong>Token Estimate:</strong> ~${data.tokenEstimate}</div>`;
    if (data.warnings && data.warnings.length > 0) {
      html += `<div style="color:orange;"><strong>Warnings:</strong> ${data.warnings.join(", ")}</div>`;
    }
    html += `<pre style="margin-top: 10px; padding: 10px; background: #1e1e1e; border: 1px solid #333; overflow-x: auto; max-height: 400px; overflow-y: auto; white-space: pre-wrap;">${data.content}</pre>`;
    html += `</div>`;
    
    viewsContent.innerHTML = html + viewsContent.innerHTML; // prepend
  } catch (err) {
    alert("Erreur réseau: " + err.message);
  }
}

document.getElementById("btn-view-skeleton").addEventListener("click", () => {
  const path = document.getElementById("project-file-select").value;
  if (!path) return;
  requestProjectView("skeleton", { path });
});

document.getElementById("btn-view-symbols").addEventListener("click", () => {
  const path = document.getElementById("project-file-select").value;
  if (!path) return;
  requestProjectView("symbols", { path });
});

document.getElementById("btn-view-raw-range").addEventListener("click", () => {
  const path = document.getElementById("project-file-select").value;
  const start = document.getElementById("raw-range-start").value;
  const end = document.getElementById("raw-range-end").value;
  if (!path) return;
  requestProjectView("raw_range", { path, lineStart: parseInt(start), lineEnd: parseInt(end) });
});

async function refreshCachedView(viewId) {
  try {
    const res = await fetch(`${API_BASE}/project/views/refresh`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ viewId })
    });
    const data = await res.json();
    if (!data.refreshed) {
      alert("Failed to refresh: " + (data.warnings ? data.warnings.join(", ") : "Unknown error"));
    }
    fetchProjectCache();
  } catch (err) {
    console.error(err);
  }
}

async function invalidateStaleViews() {
  try {
    await fetch(`${API_BASE}/project/views/invalidate-stale`, { method: "POST" });
    fetchProjectCache();
  } catch (err) {
    console.error(err);
  }
}

async function fetchProjectCache() {
  try {
    const res = await fetch(`${API_BASE}/project/views/cache`);
    if (!res.ok) return;
    const data = await res.json();
    
    const container = document.getElementById("cached-views-content");
    container.innerHTML = "";
    
    if (data.views && data.views.length > 0) {
      document.getElementById("context-views-panel").style.display = "block";
      data.views.forEach(v => {
        const div = document.createElement("div");
        div.style.padding = "5px";
        div.style.borderBottom = "1px solid #444";
        
        let staleBadge = v.stale 
          ? `<span style="color:red; font-weight:bold;">stale ⚠</span> <button onclick="refreshCachedView('${v.id}')" style="margin-left:5px; font-size:10px;">[Refresh]</button>` 
          : '<span style="color:green;">fresh</span>';
          
        let rangeStr = (v.lineStart > 0 && v.lineEnd > 0) ? ` ${v.lineStart}-${v.lineEnd}` : "";
        
        div.innerHTML = `<strong>${v.viewKind}</strong> — ${v.relativePath}${rangeStr} — ${staleBadge}`;
        container.appendChild(div);
      });
      
      const invalidateBtn = document.createElement("button");
      invalidateBtn.innerText = "Invalidate all stale";
      invalidateBtn.style.marginTop = "10px";
      invalidateBtn.addEventListener("click", invalidateStaleViews);
      container.appendChild(invalidateBtn);
    } else {
      container.innerHTML = "No cached views.";
    }
  } catch (err) {
    console.error(err);
  }
}

async function fetchJobs() {
  try {
    const sId = document.getElementById("session-select").value;
    const res = await fetch(`${API_BASE}/jobs/list?sessionId=${sId}`);
    if (!res.ok) return;
    const data = await res.json();
    
    const container = document.getElementById("jobs-content");
    if (!data.jobs || data.jobs.length === 0) {
      container.innerHTML = "No jobs.";
      return;
    }
    
    let html = "";
    data.jobs.forEach(j => {
      let statusColor = "#aaa";
      let buttonsHtml = "";
      let auditHtml = "";
      let modelBadge = "";

      if (["bjkProjectRescan", "bjkInvalidateStaleViews", "bjkExportMissionTrace"].includes(j.kind)) {
        modelBadge = `<span style="background: #7f8c8d; padding: 2px 5px; border-radius: 3px; font-size: 0.8em;">No model required</span>`;
      } else {
        if (j.status === "bjsBlockedByPolicy" && (j.resultSummary || "").includes("suitability")) {
          modelBadge = `<span style="background: #c0392b; padding: 2px 5px; border-radius: 3px; font-size: 0.8em;">Model: blocked</span>`;
        } else if (j.warnings && j.warnings.some(w => w.includes("profile") || w.includes("degrading"))) {
          modelBadge = `<span style="background: #f39c12; padding: 2px 5px; border-radius: 3px; font-size: 0.8em;">Model: warning</span>`;
        } else if (j.modelSuitabilityChecked || j.status === "bjsCompleted" || j.status === "bjsRunning") {
          modelBadge = `<span style="background: #27ae60; padding: 2px 5px; border-radius: 3px; font-size: 0.8em;">Model: OK</span>`;
        } else {
          modelBadge = `<span style="background: #34495e; padding: 2px 5px; border-radius: 3px; font-size: 0.8em;">Model: pending</span>`;
        }
      }
      
      if (j.status === "bjsRunning") {
        statusColor = "#3498db";
        buttonsHtml = `<button class="job-action-btn" data-id="${j.id}" data-action="cancel" style="background:#e74c3c;">Cancel</button>`;
      } else if (j.status === "bjsQueued") {
        statusColor = "#f1c40f";
        buttonsHtml = `<button class="job-action-btn" data-id="${j.id}" data-action="start" style="background:#2ecc71;">Start</button>
                       <button class="job-action-btn" data-id="${j.id}" data-action="cancel" style="background:#e74c3c;">Cancel</button>`;
      } else if (j.status === "bjsInterrupted") {
        statusColor = "#f39c12";
        buttonsHtml = `<div style="margin-top:5px; color:#f39c12;">Interrupted — explicit restart required</div>
                       <button class="job-action-btn" data-id="${j.id}" data-action="restart" style="background:#e67e22;">Restart</button>`;
      } else if (j.status === "bjsCompleted") {
        statusColor = "#2ecc71";
        if (j.resultSummary) auditHtml += `<div><strong>Summary:</strong> ${j.resultSummary}</div>`;
      } else if (j.status === "bjsFailed") {
        statusColor = "#e74c3c";
        if (j.resultSummary) auditHtml += `<div><strong>Summary:</strong> ${j.resultSummary}</div>`;
      } else if (j.status === "bjsCancelled") {
        statusColor = "#95a5a6";
      } else if (j.status === "bjsBlockedByPolicy") {
        statusColor = "#c0392b";
        auditHtml += `<div style="color:red; font-weight:bold;">BLOCKED BY POLICY</div>`;
      }
      
      if (j.warnings && j.warnings.length > 0) {
        auditHtml += `<div style="color:orange;"><strong>Warnings:</strong> ${j.warnings.join(", ")}</div>`;
      }
      
      if (j.ignoredPayloadFields && j.ignoredPayloadFields.length > 0) {
        auditHtml += `<div style="color:pink; font-size: 0.8em;"><strong>Ignored Hostile Fields:</strong> ${j.ignoredPayloadFields.join(", ")}</div>`;
      }
      
      html += `<div style="margin-bottom: 10px; padding: 10px; border: 1px solid #444; border-radius: 4px;">
        <div><strong>Job ID:</strong> ${j.id}</div>
        <div><strong>Kind:</strong> ${j.kind}</div>
        <div><strong>Status:</strong> <span style="color:${statusColor}">${j.status}</span></div>
        ${auditHtml}
        <div style="margin-top: 5px;">${buttonsHtml}</div>
      </div>`;
    });
    
    container.innerHTML = html;
    
    document.querySelectorAll(".job-action-btn").forEach(btn => {
      btn.addEventListener("click", async () => {
        const id = btn.getAttribute("data-id");
        const action = btn.getAttribute("data-action");
        try {
          const r = await fetch(`${API_BASE}/jobs/${id}/${action}?sessionId=${sId}`, { method: "POST" });
          if (!r.ok) {
            console.error("Action failed");
          } else {
            const rData = await r.json();
            if (action === "restart" && !rData.restartAllowed) {
              alert("Restart denied: " + (rData.warnings ? rData.warnings.join(", ") : "Blocked"));
            }
          }
          fetchJobs();
        } catch (e) {
          console.error(e);
        }
      });
    });
  } catch (err) {
    console.error(err);
  }
}

document.querySelectorAll(".job-create-btn").forEach(btn => {
  btn.addEventListener("click", async () => {
    const sId = document.getElementById("session-select").value;
    const kind = btn.getAttribute("data-kind");
    try {
      const res = await fetch(`${API_BASE}/jobs/create`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ sessionId: sId, kind: kind })
      });
      if (res.ok) fetchJobs();
    } catch (e) { console.error(e); }
  });
});

document.getElementById("btn-refresh-jobs").addEventListener("click", fetchJobs);

document.getElementById("btn-refresh-cache").addEventListener("click", () => {
  fetchProjectCache();
});

// Removed duplicate reloadAll

async function fetchDebugLast() {
  try {
    const res = await fetch(`${API_BASE}/debug/last`);
    if (!res.ok) return;
    const data = await res.json();
    
    const container = document.getElementById("debug-dryrun-content");
    if (!data.hasPatchProposal) {
      container.innerHTML = "No dry-run executed.";
      return;
    }
    
    let html = `<div><strong>Patch proposal:</strong> yes</div>`;
    if (data.targetPaths && data.targetPaths.length > 0) {
      html += `<div><strong>Files:</strong></div>`;
      data.targetPaths.forEach(p => html += `<div style="margin-left: 10px;">- ${p}</div>`);
    }
    
    html += `<div style="margin-top: 10px;"><strong>Review:</strong> ${data.patchReviewDecision}</div>`;
    html += `<div><strong>Sandbox:</strong> ${data.sandboxApplyStatus}</div>`;
    html += `<div><strong>Tests:</strong> ${data.testStatus}</div>`;
    html += `<div><strong>Promotion plan:</strong> ${data.promotionPlanStatus}</div>`;
    html += `<div><strong>Approval:</strong> ${data.approvalRequired ? "required" : "no"}</div>`;
    html += `<div><strong>Promotion attempted:</strong> ${data.promotionAttempted}</div>`;
    
    if (data.diffPreview) {
      html += `<div style="margin-top: 10px;"><strong>Diff preview:</strong></div>`;
      html += `<pre style="background: #1e1e1e; padding: 10px; border: 1px solid #333; overflow-x: auto; font-size: 0.8em; max-height: 200px; overflow-y: auto;">${data.diffPreview}</pre>`;
    }
    
    if (data.testOutputPreview) {
      html += `<div style="margin-top: 10px;"><strong>Test output:</strong></div>`;
      html += `<pre style="background: #1e1e1e; padding: 10px; border: 1px solid #333; overflow-x: auto; font-size: 0.8em; max-height: 200px; overflow-y: auto;">${data.testOutputPreview}</pre>`;
    }
    
    if (data.warnings && data.warnings.length > 0) {
      html += `<div style="margin-top: 10px; color: orange;"><strong>Warnings:</strong></div>`;
      data.warnings.forEach(w => html += `<div style="color: orange; margin-left: 10px;">- ${w}</div>`);
    }
    
    if (data.approvalTokenId && data.approvalTokenId !== "") {
      html += `<div style="margin-top: 10px;">
        <button id="btnFinalizeApprovedPatch" onclick="finalizeApprovedPatch('${data.approvalTokenId}')" style="background: #8e44ad;">Finalize approved patch</button>
      </div>`;
    }
    
    container.innerHTML = html;
  } catch (err) {
    console.error(err);
  }
}

async function finalizeApprovedPatch(tokenId) {
  const select = document.getElementById("session-select");
  const missionId = select ? select.value : "default";
  
  try {
    const res = await fetch(`${API_BASE}/promotion/finalize`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ missionId, approvalTokenId: tokenId })
    });
    const data = await res.json();
    if (data.allowed) {
      alert("Promotion successful!");
    } else {
      alert("Promotion denied: " + data.decision + "\n" + (data.reasons ? data.reasons.join(", ") : ""));
    }
    reloadAll();
  } catch (err) {
    alert("Error: " + err.message);
  }
}

async function fetchPromotionSafety() {
  try {
    const res = await fetch(`${API_BASE}/promotion/last`);
    if (!res.ok) return;
    const data = await res.json();
    
    const container = document.getElementById("promotion-safety-content");
    if (!data.finalPromotionEvaluated) {
      container.innerHTML = "No promotion evaluated.";
      return;
    }
    
    let html = `<div><strong>Final Gate:</strong> ${data.decision}</div>`;
    html += `<div><strong>Workspace hash:</strong> ${data.workspaceHashChecked ? "checked" : "not checked"}</div>`;
    html += `<div><strong>Project boundary:</strong> ${data.projectBoundaryChecked ? "checked" : "not checked"}</div>`;
    html += `<div><strong>Backup:</strong> ${data.backupCreated ? "created" : "not created"}</div>`;
    html += `<div><strong>Token:</strong> ${data.tokenConsumed ? "consumed" : "not consumed"}</div>`;
    html += `<div><strong>Promotion:</strong> ${data.promotionSucceeded ? "succeeded" : "denied"}</div>`;
    
    if (data.targetPaths && data.targetPaths.length > 0) {
      html += `<div style="margin-top: 5px;"><strong>Target Files:</strong></div>`;
      data.targetPaths.forEach(w => html += `<div style="margin-left: 10px;">- ${w}</div>`);
    }
    
    if (data.reasons && data.reasons.length > 0) {
      html += `<div style="margin-top: 5px;"><strong>Reasons:</strong></div>`;
      data.reasons.forEach(w => html += `<div style="margin-left: 10px; color: #a8a8a8;">- ${w}</div>`);
    }
    
    container.innerHTML = html;
  } catch (err) {
    console.error(err);
  }
}

async function fetchMissionLoopLast() {
  try {
    const res = await fetch(`${API_BASE}/mission/loop/last`);
    if (!res.ok) return;
    const data = await res.json();
    
    const container = document.getElementById("mission-loop-status");
    if (!data.ran) {
      container.innerHTML = "No loop executed yet.";
      return;
    }
    
    let html = `<div><strong>Last run steps:</strong> ${data.stepsRun}</div>`;
    html += `<div><strong>Stop reason:</strong> <span style="color:#e74c3c;">${data.stopReason}</span></div>`;
    if (data.blockedStep) {
      html += `<div><strong>Blocked at:</strong> ${data.blockedStep}</div>`;
    }
    container.innerHTML = html;
  } catch (err) {
    console.error(err);
  }
}

document.getElementById("btn-run-mission-loop").addEventListener("click", async () => {
  const maxSteps = parseInt(document.getElementById("loop-max-steps").value) || 5;
  const btn = document.getElementById("btn-run-mission-loop");
  btn.innerText = "Running...";
  btn.disabled = true;
  
  try {
    const res = await fetch(`${API_BASE}/mission/loop/run`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ maxSteps })
    });
    
    if (!res.ok) {
      const err = await res.json();
      alert("Error: " + err.error);
    }
  } catch (err) {
    alert("Network error: " + err.message);
  } finally {
    btn.innerText = "Run Safe Steps";
    btn.disabled = false;
    reloadAll();
  }
});
