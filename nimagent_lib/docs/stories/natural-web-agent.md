# Natural Web Agent & Cross-Service Orchestration

## STORY-001: Extend Message Type for Multimodal Content

**As a** nimagent_lib developer
**I want** the `Message` type to carry image and binary attachments
**So that** agents can process visual information from web pages and apps

### Acceptance Criteria
- [ ] `Message` type gains an optional `attachments: seq[Attachment]` field
- [ ] `Attachment` type supports at minimum: `mimeType`, `data` (base64 string), and `filename`
- [ ] `messages.nim` remains backward-compatible: text-only messages serialize exactly as before
- [ ] `buildContext()` in `basic_memory.nim` passes attachments through without loss
- [ ] `when isMainModule` smoke test creates a message with a PNG attachment and asserts round-trip serialization

### Edge Cases
- Very large images (>5 MB base64): `buildContext()` drops them with a warning rather than crashing the token limit
- Empty attachment list: behaves identically to current text-only flow
- Unsupported mime type: stored as-is; provider layer decides whether to reject

### Notes
- [INTEGRATION] Touches `src/messages.nim`, `src/memory/basic_memory.nim`, and every provider's `generate()`
- [DEPENDENCY] No upstream story — this is the foundation

---

## STORY-002: Add Vision Support to LLM Providers

**As a** agent operator
**I want** OpenAI, Anthropic, Gemini, and Ollama providers to accept image attachments in chat
**So that** multimodal models can reason about screenshots and UI state

### Acceptance Criteria
- [ ] `OpenAIProvider.generate()` serializes image attachments into `image_url` / `image_url.base64` objects in the messages array
- [ ] `AnthropicProvider.generate()` serializes images into `source.type = "base64"` blocks inside the content array
- [ ] `GeminiProvider.generate()` encodes images as `inlineData` parts in the contents payload
- [ ] `OllamaProvider.generate()` encodes images in the `images` array of the chat request
- [ ] Each provider's `supportsVision()` returns true for known vision-capable model strings (e.g. `gpt-4o`, `claude-3`, `gemini-pro-vision`, `llava`)
- [ ] If a provider receives an image but `supportsVision()` is false, it raises a clear `ValueError` before the network call

### Edge Cases
- Mixed text + image message: both payloads are present and ordered correctly per provider spec
- Multiple images in one message: serialized as multiple `image_url` / parts / entries
- Ollama model lacks vision mmproj: provider-side guard raises before attempting the call

### Notes
- [INTEGRATION] Touches every file in `src/providers/`
- [DEPENDENCY] STORY-001 — attachments must exist first

---

## STORY-003: Stealth Browser Core

**As a** agent operator
**I want** a headless browser that evades common anti-bot detection
**So that** agents can interact with websites (Amazon, WhatsApp Web, email UIs) without being blocked

### Acceptance Criteria
- [ ] New `src/tools/builtin/browser/` directory houses the browser subsystem
- [ ] `BrowserController` type manages a single browser instance lifecycle (launch, new page, close)
- [ ] Under the hood it spawns a Python subprocess running Playwright with `playwright-stealth` + fingerprint rotation
- [ ] Launch arguments disable automation flags: `--disable-blink-features=AutomationControlled`, inject `navigator.webdriver = false`, rotate viewport / locale / timezone
- [ ] Nim side communicates with the Python bridge via JSON-over-stdin/stdout (no TCP port exposure)
- [ ] `browserLaunch()`, `browserNewPage(url)`, `browserClose()` exposed as low-level `llmTool` tools
- [ ] `when isMainModule` smoke test launches the browser, navigates to a test page, asserts title contains expected text, then closes cleanly

### Edge Cases
- Python / Playwright not installed: `browserLaunch()` returns a clear error message suggesting installation, does not crash the agent loop
- Anti-bot page still triggers (e.g. CAPTCHA): tool result contains the page HTML + a flag `antibot_detected: true` so the agent can decide next steps
- Browser process dies unexpectedly: Nim side detects EOF on stdout, kills zombie process, and returns an error result

### Notes
- [INTEGRATION] Touches `src/tools/builtin.nim` (export aggregator) and `src/tools/builtin/browser/`
- [DEPENDENCY] No upstream story — stands alone, but multimodal stories unlock its full potential
- **Security note:** The browser runs in a sandboxed subprocess but can access the network. Mark tools with `tpDangerous` permission.

---

## STORY-004: Vision-Based Page Understanding

**As a** super agent
**I want** to capture a screenshot of the current browser page and ask the vision model what it sees
**So that** I can understand UI state, locate buttons, and verify outcomes visually

### Acceptance Criteria
- [ ] `browserScreenshot(fullPage: bool = false): Future[string]` tool returns a base64 PNG
- [ ] `browserAnalyzePage(): Future[string]` tool: screenshots the page, attaches the image to a new `Message`, calls the agent's own provider with a vision prompt (e.g. "Describe the page. List all clickable elements with approximate coordinates."), and returns the model's description
- [ ] Screenshot is downscaled to max 1280×1280 before base64 encoding to stay within context limits
- [ ] If the provider does not support vision, `browserAnalyzePage()` falls back to extracting accessible text + DOM structure via the Python bridge

### Edge Cases
- Page not loaded / blank screenshot: returns `"[blank page]"` plus the last known URL
- Screenshot exceeds memory after downscale: apply JPEG compression (quality 70) as secondary fallback
- Vision model hallucinates coordinates: downstream click tool must validate coordinates against viewport bounds

### Notes
- [INTEGRATION] Uses `src/messages.nim` attachment field and provider vision paths
- [DEPENDENCY] STORY-001, STORY-002, STORY-003

---

## STORY-005: Natural Web Interaction Tools

**As a** super agent
**I want** to click, type, scroll, and submit forms through the stealth browser
**So that** I can complete workflows (login, search, purchase, send message) naturally

### Acceptance Criteria
- [ ] `browserClick(selector: string, x: int = 0, y: int = 0)` — prefers selector; falls back to coordinates if selector empty
- [ ] `browserType(selector: string, text: string, delayMs: int = 50)` — types character-by-character with randomized delay (30–70 ms) to mimic human typing
- [ ] `browserScroll(direction: string, amount: int)` — scrolls with randomized small pauses
- [ ] `browserSubmit(selector: string)` — clicks a submit button or presses Enter on a form
- [ ] `browserSelectOption(selector: string, value: string)` — selects dropdown option by visible text or value
- [ ] `browserWaitFor(selector: string, timeoutSec: int = 10)` — waits until element appears or timeout
- [ ] Every interaction inserts a random 200–800 ms pause after the action
- [ ] All selectors support CSS and XPath; invalid selector returns clear error, no crash

### Edge Cases
- Element not found within timeout: tool returns `"[element not found: selector]"` and current page HTML snippet
- Coordinates out of viewport: clamped to viewport bounds with a warning in the result
- Double-click or rapid sequential clicks: automatically throttled to >500 ms apart

### Notes
- [INTEGRATION] Touches `src/tools/builtin/browser/` only
- [DEPENDENCY] STORY-003
- [INTEGRATION] Action validator should flag `browserClick` on external domains as `tpDangerous`

---

## STORY-006: Email Integration (IMAP/SMTP)

**As a** super agent
**I want** to read emails and send replies through standard mail protocols
**So that** I can manage inboxes without relying on a browser

### Acceptance Criteria
- [ ] `emailRead(folder: string = "INBOX", limit: int = 10)` — connects via IMAP, returns structured JSON list of emails (subject, from, date, body text preview, uid)
- [ ] `emailSend(to, subject, body, cc = "", bcc = "")` — connects via SMTP and sends message
- [ ] Connection credentials read from environment: `EMAIL_IMAP_HOST`, `EMAIL_IMAP_USER`, `EMAIL_IMAP_PASS`, `EMAIL_SMTP_HOST`, etc.
- [ ] TLS enforced by default; explicit `insecure: bool = false` parameter for local test servers only
- [ ] Body is plain text; HTML bodies are stripped to text on read, sent as multipart alternative on send
- [ ] `when isMainModule` smoke test uses a mock IMAP/SMTP or a local Mailhog / GreenMail if available

### Edge Cases
- Connection timeout: retries once after 5 s, then returns error with diagnostics
- Empty inbox: returns `"[]"` with a clear status message
- Large attachment on incoming email: preview truncated to first 100 KB text; full blob not downloaded
- Invalid credentials: returns error prompting the user to check environment variables

### Notes
- [INTEGRATION] New tools in `src/tools/builtin/email.nim`; exported via `src/tools/builtin.nim`
- [DEPENDENCY] No upstream story — low risk, can be built in parallel with browser stories
- **Security:** Mark `emailSend` as `tpDangerous`; `emailRead` as `tpSafe` with read-only flag

---

## STORY-007: WhatsApp Integration (Low-Risk Path)

**As a** super agent
**I want** to send and receive WhatsApp messages through the official Business API
**So that** I can communicate without violating Terms of Service or risking account bans

### Acceptance Criteria
- [ ] `whatsappSend(to: string, message: string)` — sends a text message via WhatsApp Business API (Cloud API v18.0+)
- [ ] `whatsappReceive(limit: int = 10)` — fetches recent inbound messages via webhooks or explicit GET (if webhook not configured)
- [ ] Credentials from environment: `WHATSAPP_API_TOKEN`, `WHATSAPP_PHONE_NUMBER_ID`, `WHATSAPP_BUSINESS_ACCOUNT_ID`
- [ ] Validates `to` as E.164 format before sending; returns clear error if malformed
- [ ] Rate limiting: enforces max 1 message / 3 s per recipient to stay within Meta guidelines
- [ ] If WhatsApp Business API credentials are absent, falls back to a browser-based bridge (STORY-003 + WhatsApp Web) with an explicit warning that this is higher-risk
- [ ] `when isMainModule` smoke test sends a message to a test number or mocks the API response

### Edge Cases
- Number not registered on WhatsApp: API returns error 404; tool surfaces `"Number not on WhatsApp"` to the agent
- Message template required for first contact: tool auto-detects 131021 error and returns a prompt to define a template first
- Webhook payload missing: `whatsappReceive()` returns `"[webhook not configured — falling back to recent messages via API]"` and polls the messages endpoint
- Meta API rate limit (429): exponential backoff 5 s / 15 s / 60 s, then fail with rate-limit notice

### Notes
- [INTEGRATION] `src/tools/builtin/whatsapp.nim`; exported via `src/tools/builtin.nim`
- [DEPENDENCY] STORY-003 for the fallback browser path; API path is independent
- **Risk mitigation:** Official API is the default. Browser fallback is gated behind an explicit `WHATSAPP_USE_WEB_FALLBACK=true` env var.

---

## STORY-008: E-Commerce Browser Automation (Amazon)

**As a** super agent
**I want** to search, compare, and purchase products on Amazon through the stealth browser
**So that** I can fulfill shopping tasks autonomously

### Acceptance Criteria
- [ ] `amazonSearch(query: string, category: string = "", maxResults: int = 5)` — uses browser to search, returns structured list (title, price, rating, ASIN, URL)
- [ ] `amazonProductDetails(asin: string)` — opens product page, extracts description, price, availability, seller
- [ ] `amazonAddToCart(asin: string, quantity: int = 1)` — navigates to product, clicks Add to Cart, confirms cart update
- [ ] `amazonGetCartSummary()` — returns cart items, subtotal, and estimated tax
- [ ] `amazonCheckout()` — **deliberately restricted**: proceeds only to the review-order page, stops before final "Place your order" click, and returns a summary for human approval
- [ ] All Amazon interactions use the stealth browser with human-like delays (2–5 s between actions)
- [ ] CAPTCHA or OTP detected: tool immediately halts, returns page screenshot + `"[human intervention required: CAPTCHA/OTP detected]"`
- [ ] `when isMainModule` smoke test runs against a local mock HTML page or `httpbin` to verify selector logic without hitting live Amazon

### Edge Cases
- Product out of stock: returns `"out of stock"` and skips add-to-cart
- Price changes between search and detail page: returns both prices with a warning
- Login wall detected: returns `"[login required]"` + screenshot; never attempts credential injection
- Cart already contains items: `amazonAddToCart()` appends; `amazonGetCartSummary()` reflects merged cart

### Notes
- [INTEGRATION] `src/tools/builtin/ecommerce.nim` (Amazon-specific); exported via `src/tools/builtin.nim`
- [DEPENDENCY] STORY-003, STORY-005
- **Security / Risk:** `amazonCheckout()` is intentionally incomplete. The final purchase click requires human confirmation. This tool is marked `tpRequiresConfirmation`.

---

## STORY-009: Cross-Service Context Orchestration

**As a** super agent operator
**I want** the agent to maintain a unified session context when switching between email, WhatsApp, and Amazon
**So that** the agent remembers state across services (e.g. "I just ordered X on Amazon, now I need to notify Y on WhatsApp")

### Acceptance Criteria
- [ ] `ServiceContext` type stores: `serviceName`, `currentUrl` or `endpoint`, `lastAction`, `lastResult`, `timestamp`, and a `stateJson` blob
- [ ] `ContextSwitch` tool: `switchContext(targetService: string, goal: string)` — logs the switch, injects a system note into memory summarizing the previous service state, and initializes the new service
- [ ] `getCurrentContext(): ServiceContext` — returns the active context so the agent knows where it is
- [ ] `contextHistory(): seq[ServiceContext]` — returns last N contexts for continuity
- [ ] When switching from Amazon (cart with items) to WhatsApp, the context note includes: `"Amazon cart: 2 items, $47.50, awaiting checkout confirmation"`
- [ ] `when isMainModule` smoke test simulates: Email → Amazon search → WhatsApp notify → assert context history contains all three services with correct state snapshots

### Edge Cases
- Switch to a service that failed previously (e.g. WhatsApp rate-limited): context note includes the error so the agent does not retry blindly
- Circular switches (Email → Amazon → Email → Amazon): context deduplication keeps only the last 10 unique (service, goal) pairs to avoid infinite growth
- Simultaneous multi-service request ("check email AND send WhatsApp"): orchestrator serializes operations in a safe order (reads first, writes second)

### Notes
- [INTEGRATION] Touches `src/agent.nim` (context injection into ReAct loop), `src/memory/basic_memory.nim`, and `src/tools/builtin/orchestrator.nim`
- [DEPENDENCY] STORY-006, STORY-007, STORY-008 — needs the individual service tools to exist first
- **Risk mitigation:** The orchestrator does not auto-execute destructive actions across services. It always pauses for confirmation when a write action (> $0, outbound message, email send) follows a read action on a different service.
