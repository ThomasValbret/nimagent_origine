# Architecture: Natural Web Agent & Cross-Service Orchestration

## Requirements

### Functional Requirements

| ID | Requirement | Story |
|----|------------|-------|
| FR-001 | `Message` type carries image/binary attachments without breaking text-only serialization | STORY-001 |
| FR-002 | OpenAI, Anthropic, Gemini, and Ollama providers serialize image attachments into provider-native API formats | STORY-002 |
| FR-003 | A stealth browser launches via a Python Playwright bridge with anti-bot fingerprinting | STORY-003 |
| FR-004 | The agent can capture a page screenshot and feed it to a vision model for UI understanding | STORY-004 |
| FR-005 | The agent can click, type, scroll, select, and submit forms with human-like randomized delays | STORY-005 |
| FR-006 | The agent can read and send emails via IMAP/SMTP using environment credentials | STORY-006 |
| FR-007 | The agent can send and receive WhatsApp messages via the official Business API, with an opt-in browser fallback | STORY-007 |
| FR-008 | The agent can search Amazon, view product details, manage a cart, and pause before final checkout | STORY-008 |
| FR-009 | The agent maintains and switches service context (email ↔ WhatsApp ↔ Amazon) with state snapshots in memory | STORY-009 |

### Non-Functional Requirements

| ID | Requirement | Target |
|----|------------|--------|
| NFR-001 | Anti-bot evasion pass rate on DuckDuckGo, Amazon, and WhatsApp Web | > 90 % of automated test navigations complete without CAPTCHA or block page |
| NFR-002 | Vision payload size per screenshot | ≤ 1 MB base64 after downscale/compression |
| NFR-003 | Tool action human-likeness delay | 200 ms – 5 s randomized, tunable per domain |
| NFR-004 | WhatsApp message rate limit compliance | ≤ 1 msg / 3 s per recipient |
| NFR-005 | Amazon checkout safety | Final "Place your order" is NEVER auto-clicked; human confirmation required |
| NFR-006 | Cross-service context history retention | Last 10 unique (service, goal) pairs |
| NFR-007 | Nim compilation compatibility | Builds with both `asyncdispatch` (default) and `chronos` (`-d:useChronos`) |

---

## Architecture Decision Records

### ADR-001: Browser Engine — Playwright Python Bridge vs Native Nim CDP

**Status:** Accepted
**Date:** 2026-05-12

**Context:** We need a full browser with JavaScript execution, stealth fingerprinting, and screenshot capability. Nim has no mature headless-browser library comparable to Puppeteer or Playwright. Options:
- Build a native Nim WebSocket client speaking Chrome DevTools Protocol (CDP) directly.
- Spawn a Python subprocess using Playwright + `playwright-stealth`.
- Spawn a Node.js subprocess using Puppeteer + `puppeteer-extra-plugin-stealth`.

**Decision:** Use a Python subprocess bridge (Playwright + `playwright-stealth`).

**Consequences:**
- Positive: Immediate access to a battle-tested stealth stack; Playwright has built-in wait strategies, selectors, and tracing.
- Positive: Python ecosystem has `playwright-stealth` and `fingerprint-suite` for rapid fingerprint rotation.
- Negative: Runtime dependency on Python 3.9+ and `pip install playwright playwright-stealth`; not pure Nim.
- Negative: JSON-over-stdio bridge adds ~20–50 ms latency per call.
- Negative: Process lifecycle management is required (zombie cleanup on crash).

**Alternatives Considered:**
- Native Nim CDP client — rejected because implementing stealth patches (e.g. overriding `navigator.webdriver`, canvas noise, WebGL spoofing) in Nim would require months of work and constant maintenance against Chrome updates.
- Node.js Puppeteer bridge — rejected because the team has stronger Python familiarity in the Nim community around this project, and Playwright's auto-wait selectors reduce flaky interactions.

---

### ADR-002: Multimodal Attachment Format — Inline Base64 vs URL References

**Status:** Accepted
**Date:** 2026-05-12

**Context:** Images must flow from the browser/screenshot layer through `Message` into provider API calls. We can either embed base64 directly in `Message` or store images externally and pass URLs.

**Decision:** Inline base64 stored inside `Message.attachments`.

**Consequences:**
- Positive: Zero external infrastructure (no CDN, no temp file cleanup).
- Positive: Works identically across local Ollama and cloud APIs.
- Negative: Increases JSON serialization size; large images bloat the context window.
- Negative: Every provider's `generate()` must encode/decode the same payload.

**Alternatives Considered:**
- File-URL references (`file:///tmp/…`) — rejected because many providers (OpenAI cloud, Anthropic) do not accept local file URLs in their HTTP API; only base64 or remote HTTPS URLs are portable.
- External object store (S3/minio) — rejected because it introduces deployment complexity and network latency for a local-first agent library.

**Mitigation:** Downscale screenshots to 1280×1280 and compress JPEG quality 70 before base64 encoding. Warn/drop if still > 1 MB.

---

### ADR-003: WhatsApp Integration Strategy — Official Business API First

**Status:** Accepted
**Date:** 2026-05-12

**Context:** WhatsApp Web (unofficial) via browser automation is widely used but violates Meta's Terms of Service and carries a high ban risk. The official WhatsApp Business API requires Meta approval and a business account but is TOS-compliant and stable.

**Decision:** Official WhatsApp Business API is the **default** and **recommended** path. Browser-based WhatsApp Web is an **opt-in fallback** gated by `WHATSAPP_USE_WEB_FALLBACK=true`.

**Consequences:**
- Positive: Low ban risk; scalable; supports templates and webhooks.
- Positive: Clear rate-limit documentation from Meta (1 msg / 3 s per recipient).
- Negative: Requires a Meta developer account, phone number ID, and API token.
- Negative: Template messages are required for first contact, adding friction.

**Alternatives Considered:**
- WhatsApp Web via Puppeteer/Playwright as primary — rejected because "limiter la prise de risque" is an explicit user requirement; WhatsApp Web bans are unpredictable and can disable the phone number permanently.
- Third-party gateway (Twilio, 360dialog) — rejected to avoid additional vendor lock-in and cost; direct Meta Cloud API is free-tier friendly.

---

### ADR-004: Anti-Bot Fingerprinting — Community Stealth Plugins vs Custom Evasion

**Status:** Accepted
**Date:** 2026-05-12

**Context:** Anti-bot systems (DataDome, PerimeterX, Cloudflare) detect headless Chrome via automation flags, inconsistent WebGL fingerprints, and behavioral biometrics (mouse movement timing, typing cadence).

**Decision:** Leverage `playwright-stealth` + `fingerprint-suite` for fingerprint patching, and supplement with Nim-side randomized human delays (200 ms – 5 s) and viewport/locale rotation.

**Consequences:**
- Positive: Community plugins stay updated with detection vectors; Nim side handles behavior timing.
- Positive: Separation of concerns: Python bridge handles browser fingerprint, Nim side handles action timing.
- Negative: If `playwright-stealth` lags behind a new detection vector, evasion degrades until the Python dependency is updated.
- Negative: Behavioral biometrics (mouse paths) are not yet implemented; only delay randomization is in scope for MVP.

**Alternatives Considered:**
- Fully custom evasion patches injected per site — rejected because it is unmaintainable across Amazon, WhatsApp Web, and generic sites.
- Commercial anti-bot service (ScrapingBee, Bright Data) — rejected to keep the stack self-hosted and avoid per-request cost.

---

### ADR-005: Cross-Service State — In-Memory Context vs Persistent Storage

**Status:** Accepted
**Date:** 2026-05-12

**Context:** When the agent switches from Amazon to WhatsApp, it needs to remember cart state. Should this state live in the agent's RAM (memory system) or be persisted to disk / a database?

**Decision:** In-memory `ServiceContext` stored in the agent's working memory, injected into the ReAct loop as system notes. Not persisted to disk.

**Consequences:**
- Positive: No new storage dependency; leverages existing `basic_memory.nim`.
- Positive: State dies with the agent process, which is a safety feature (no leftover cart data on disk).
- Negative: Agent restart loses cross-service history.
- Negative: Long-running agents could accumulate context bloat; mitigated by deduplication and 10-pair limit.

**Alternatives Considered:**
- SQLite persistence — rejected because it adds a dependency and the user did not request long-lived state; also, security-sensitive data (cart contents, WhatsApp numbers) should not linger on disk by default.
- Letta / episodic memory integration — rejected as post-MVP enhancement; current memory architecture is sufficient for short-session orchestration.

---

## Dependencies

| Package / Runtime | Version | Purpose |
|-------------------|---------|---------|
| Python | 3.9+ | Runtime for the browser bridge subprocess |
| Playwright (PyPI) | >= 1.43 | Browser automation, selectors, screenshots |
| playwright-stealth (PyPI) | >= 1.0 | Fingerprint patching (navigator.webdriver, plugins, etc.) |
| Nim stdlib — `osproc` | bundled | Spawn and communicate with Python bridge |
| Nim stdlib — `json` | bundled | JSON serialization of bridge commands and responses |
| Nim stdlib — `base64` | bundled | Base64 encoding of screenshots for multimodal payloads |
| Nim stdlib — `asyncdispatch` or `chronos` | bundled | Async I/O for bridge stdout reading |
| `chronos` (optional) | latest | Alternative async backend if `-d:useChronos` is set |

> **BINDING:** The implementer MUST install and import every package listed here. A stub that silently skips the browser launch if Python is missing is a STUB. A hardcoded "it works" response from `browserScreenshot` is a STUB.

---

## Integration Pattern

The new browser and service modules integrate into the existing nimagent_lib ReAct loop as **tools** registered on the `ToolRegistry`.

- **Entry point:** `src/tools/builtin.nim` exports `browserLaunchTool()`, `browserClickTool()`, `whatsappSendTool()`, `emailReadTool()`, `amazonSearchTool()`, `switchContextTool()`, etc.
- **Data flow:**
  1. Agent ReAct loop calls `provider.generate(context, toolsSchema)`.
  2. LLM emits a tool call (e.g. `browserAnalyzePage`).
  3. `ToolRegistry` dispatches to the Nim tool proc.
  4. Nim tool sends a JSON command to the Python bridge via stdin.
  5. Python bridge runs Playwright, returns JSON result + optional base64 screenshot.
  6. Nim tool converts result to a `Message` (text + optional image attachment).
  7. Message is appended to memory and fed back into the next LLM turn.
- **Events:** No new event bus events are required for MVP. `onToolCall` / `afterToolCall` hooks already exist in `Agent.hooks`.
- **Multimodal flow:** When a tool returns an image, the tool proc creates a `Message(role = Tool, content = resultText, attachments = @[Attachment(...)]`). `buildContext()` passes attachments into the provider's `generate()`, which serializes them according to ADR-002.

> **BINDING:** The implementer MUST follow this pattern exactly. Browser tools must go through the Python bridge. Images must flow through `Message.attachments`. Providers must reject vision payloads if `supportsVision()` is false.

---

## File Structure

```
src/
├── messages.nim                          # UPDATED: Attachment field added
├── memory/
│   └── basic_memory.nim                  # UPDATED: Attachment passthrough in buildContext()
├── providers/
│   ├── base.nim                          # UPDATED: generate() signature accepts attachments (if needed)
│   ├── openai_compatible.nim             # UPDATED: image_url base64 serialization
│   ├── anthropic.nim                     # UPDATED: source.base64 block serialization
│   ├── gemini.nim                        # UPDATED: inlineData part serialization
│   └── ollama.nim                        # UPDATED: images array serialization
├── tools/
│   ├── builtin.nim                       # UPDATED: exports new tool constructors
│   ├── builtin/
│   │   ├── browser/
│   │   │   ├── controller.nim            # BrowserController, launch/close, bridge lifecycle
│   │   │   ├── bridge.py                 # Python Playwright bridge (stealth, CDP commands)
│   │   │   ├── screenshots.nim           # Capture, downscale, compress, base64 encode
│   │   │   ├── interactions.nim          # Click, type, scroll, select, submit with human delays
│   │   │   ├── vision.nim                # browserAnalyzePage: screenshot + vision model call
│   │   │   ├── anti_bot.nim              # Fingerprint rotation config, delay randomization helpers
│   │   │   └── amazon.nim                # Amazon-specific selectors and flow
│   │   ├── whatsapp.nim                  # Business API + optional Web fallback
│   │   ├── email.nim                     # IMAP read + SMTP send
│   │   └── orchestrator.nim              # ServiceContext, switchContext, contextHistory
│   └── permissions.nim                   # UPDATED: tpDangerous flags for browser/ecommerce tools
├── harness/
│   └── action_validator.nim              # UPDATED: domain validation for browserClick on external URLs
└── Eve.nim                               # UPDATED: Example wiring of new tools
```

---

## External Services

| Service | Purpose | Auth | Rate Limit |
|---------|---------|------|------------|
| Meta WhatsApp Cloud API v18.0+ | Send/receive WhatsApp messages | Bearer token (`WHATSAPP_API_TOKEN`) + Phone Number ID | 1 msg / 3 s per recipient (Meta guideline) |
| IMAP server (generic) | Read email | `EMAIL_IMAP_USER` + `EMAIL_IMAP_PASS` | Depends on provider; no hard limit imposed by us |
| SMTP server (generic) | Send email | `EMAIL_SMTP_USER` + `EMAIL_SMTP_PASS` | Depends on provider; typically 100–500 / day |
| Amazon.com | Product search, cart, checkout preview | None for browse; login required for checkout | No explicit API limit; human-like delays enforced |
| WhatsApp Web (fallback) | Send/receive via browser | WhatsApp QR scan once per session | No official limit; ban risk if too fast |

---

## Security Considerations

- **Input validation:** All `browserClick` selectors are validated as CSS/XPath strings; raw JavaScript injection through selectors is rejected by Playwright's built-in selector engine.
- **Auth / authz:** Email and WhatsApp credentials live only in environment variables. Never log them. Never return them in tool results.
- **Data handling:** Screenshots may contain PII (emails, addresses, order details). They live only in `Message.attachments` (RAM) and are not persisted to disk unless the agent's `autoSaveMemory` is enabled — in which case the user must be warned.
- **OWASP — Insecure Deserialization:** The Python bridge reads JSON from stdin. It must reject any command field not in the allow-list (`goto`, `click`, `type`, `screenshot`, etc.) and must never execute arbitrary Python code passed from Nim.
- **OWASP — Broken Access Control:** `amazonCheckout()` stops before the final purchase click. A hardcoded selector whitelist prevents any tool from clicking "Place your order" or equivalent submit buttons. This is enforced in `src/tools/builtin/browser/amazon.nim`.
- **OWASP — Security Misconfiguration:** TLS is mandatory for IMAP/SMTP. The `insecure: bool = false` parameter must be explicitly set to `true` to allow plaintext — and this triggers a warning log.
- **OWASP — Insufficient Logging & Monitoring:** Every browser action logs its target URL and selector (but never credentials) through the existing `Agent.config.enableTracing` path.
- **WhatsApp risk:** If the browser fallback is enabled, the agent must warn the user that this violates Meta TOS and risks a permanent ban. The warning is emitted as the first line of every `whatsappSend` result when `WHATSAPP_USE_WEB_FALLBACK=true`.
