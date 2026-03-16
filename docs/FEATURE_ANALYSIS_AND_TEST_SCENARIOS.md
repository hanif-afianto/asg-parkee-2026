# PARKEE Online Receipt – Feature Analysis & Test Scenarios

## 1. Feature Analysis

### Feature Overview

**Online Receipt** lets users view parking transaction details in the browser after scanning a barcode at the exit gate. No app install is required; a short URL (`https://r.parkee.app/?l=...&ps=...`) encodes location and receipt identifiers. The page shows location, operator, receipt ID, vehicle info, times, duration, fee breakdown, payment method, and actions (Share, Download). A rating/review section exists; **reviews must not be submitted** during testing.

### User Flow

1. User exits parking and scans barcode at gate.
2. User receives or sees URL (e.g. printed, SMS, or displayed).
3. User opens URL in a browser (mobile or desktop).
4. Page loads and displays receipt with transaction details.
5. User may Share receipt or Download (if available).
6. User may rate (out of scope for test execution).

### Key Components

| Component | Description |
|----------|-------------|
| **URL / deep link** | `r.parkee.app` with query params `l` (location) and `ps` (receipt/session ID). |
| **Receipt content** | Location name, operator logo, receipt ID, amount (IDR), vehicle number/type, gate, entry/exit time, duration, insurance, fee breakdown, total, payment method. |
| **Actions** | Share Receipt, Download. |
| **Footer** | Contact, social links, PARKEE branding. |
| **Rating** | Present in UI but must not be submitted in tests. |

### Potential Risks

- **Invalid/expired links**: Wrong or old `l`/`ps` may show errors or wrong data.
- **IDOR**: Manipulating `ps` could expose other users’ receipts.
- **Sensitive data**: Receipt ID, vehicle number, amount could be over-exposed (e.g. in logs, referrer, analytics).
- **Availability**: Page depends on network and backend; slow or failed API can break UX.
- **Compatibility**: Must work across browsers and mobile viewports.

---

## 2. Test Scenario Design

| Test ID | Scenario | Steps | Expected Result | Priority |
|---------|----------|--------|------------------|----------|
| TC-01 | As a registered user, I want to open a valid receipt link so that I can view my transaction details | 1. Navigate to URL with `l=06R` and `ps=06R4OL0DACB0` 2. Verify page title 3. Assert Receipt ID element is present 4. Verify transaction details (IDR) | Receipt page renders successfully; title is correct, and transaction amount sections appear. | P0 |
| TC-02 | As a registered user, I want to see all sections on my receipt so that I can verify my parking session details | 1. Navigate to URL with `l=06R` and `ps=06R4OL0DACB0` 2. Check for Thank you, IDR, Vehicle, Total, Share, Download, Duration | All primary UI components and data headers are visibly rendered in the DOM. | P0 |
| TC-03 | As a user, I want clearly invalid receipt IDs to show an appropriate error message without leaking sensitive data | 1. Navigate to URL with `l=06R` and `ps=INVALID_ID_123` | Secure error message element displays; page does not crash to a blank white screen. | P0 |
| TC-04 | As a user, I want expired receipt links to fail gracefully so that I am notified why I cannot view it | 1. Navigate to URL with `l=06R` and `ps=INVALID_ID_123` (simulating expired) | Navigates successfully but displays graceful failure state instead of exposing stack traces. | P1 |
| TC-05 | As an API consumer, I expect missing L parameters to be handled with a clear error message instead of an internal server error | 1. Navigate to URL with `l=` (empty) and `ps=06R4OL0DACB0` | System intercepts the missing parameter; avoids 500 error and displays user-friendly fallback. | P0 |
| TC-06 | As an API consumer, I expect missing PS parameters to be handled gracefully without crashing the application | 1. Navigate to URL with `l=06R` and `ps=` (empty) | System intercepts the missing parameter; handles structural impact securely without crashing. | P0 |
| TC-07 | As a user, I expect corrupted query strings to be handled gracefully so the application does not crash | 1. Navigate to URL with `l=06R` and `ps=%00%00` | Malformed/URL-encoded payload is safely aborted or escaped by routing layer. | P1 |
| TC-08 | As an API consumer, I expect empty parameters to be reliably caught and redirected | 1. Navigate to URL with `l=` (empty) and `ps=` (empty) | Empty routing context behaves predictably, avoiding unhandled application-level panics. | P1 |
| TC-09 | As a security-conscious user, I want the system to prevent unauthorized Receipt ID manipulation to protect my data (IDOR) | 1. Navigate to URL with `l=06R` and `ps=06R4OL0DACB0_OTHER` | 403 Forbidden/404 Not Found error state triggers; receipt data leaks are prevented. | P0 |
| TC-10 | As a user, I expect unauthorized access to receipts to be properly vetted according to platform security policy | 1. Navigate to URL with `l=06R` and `ps=06R4OL0DACB0` | Either loads if designated public, or triggers expected auth portal if gated. | P1 |
| TC-11 | As a security-conscious user, I want no sensitive information exposed in the URL or page logs | 1. Navigate to URL with `l=06R` and `ps=06R4OL0DACB0` 2. Verify URL string against `https://` protocol prefix | Connection is secure via HTTPS; client-side exposure paths are locked down. | P1 |
| TC-12 | As a registered user, I want to view a well-structured receipt layout so that I can easily read headings and values | 1. Navigate to URL with `l=06R` and `ps=06R4OL0DACB0` 2. Scan core text headers (`Vehicle`, `Total`, `IDR`) | Content architecture is logical, readable, and properly ordered. | P1 |
| TC-13 | As a mobile user, I want the receipt to be responsive and fully readable without horizontal scrolling | 1. Set browser viewport size to `width=375` and `height=667` 2. Navigate to valid receipt 3. Verify horizontal `scrollWidth` bounds | `document.body.scrollWidth` strictly equal to viewport width; Share/Download buttons remain usable. | P0 |
| TC-14 | As a registered user, I want to share my receipt so that I can send it to others without encountering errors | 1. Navigate to URL with `l=06R` and `ps=06R4OL0DACB0` 2. Trigger `Click Element` on the SHARE button | Associated sub-menu or native share bridge successfully initiates without breaking page DOM. | P2 |
| TC-15 | As a registered user, I want to download my receipt so that I can keep a copy locally without the page crashing | 1. Navigate to URL with `l=06R` and `ps=06R4OL0DACB0` 2. Trigger `Click Element` on the Download button | PDF generation engine triggers natively; underlying browser tab persists without unhandled exit. | P2 |
| TC-16 | As a user, I want a clear message when a network failure occurs so I know the receipt did not load | 1. Simulate offline / timeout 2. Open receipt | Retry or error message; no white screen | P1 |
| TC-17 | As a user, I expect backend errors to show polite warnings instead of confusing system stack traces | 1. Mock or trigger 5xx 2. Open receipt | Error message; no raw stack trace to user | P1 |
| TC-18 | As a user, I expect a loading indicator or timeout message if the backend responds slowly | 1. Throttle backend 2. Open receipt | Loading state then content or timeout message | P2 |
| TC-19 | As a user, I want the page to load quickly so I am not kept waiting | 1. Open receipt 2. Measure load time | Load (e.g. LCP or full receipt) under threshold (e.g. &lt; 5s) | P1 |
| TC-20 | As a system administrator, I want concurrent requests to be rate-limited gracefully to protect service availability | 1. Open same receipt with many concurrent requests | All get valid response or rate-limit message; no crash | P2 |
| TC-21 | As a security-conscious user, I expect malicious XSS inputs in receipt data to be safely escaped | 1. If possible, use receipt with script-like content 2. Render | No script execution; safe escaping | P0 |
| TC-22 | As a user, I expect special characters in URL parameters to be neutralized safely to prevent crashes | 1. Navigate to URL with `l=06R` and `ps=!!@@##` (invalid format) | Prohibited execution payloads do not run; application intercepts safely. | P1 |
| TC-23 | As a system, I expect overly long receipt IDs to be truncated or rejected securely to prevent overflows | 1. Navigate to URL with `l=06R` and `ps=ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789EXTRA` | Excessive string buffers do not crash logic handlers. | P2 |
| TC-24 | As a security-conscious user, I want my receipt to securely load over HTTPS so that my transaction data is protected | 1. Navigate to URL with `l=06R` and `ps=06R4OL0DACB0` 2. Run HTTPS mixed-content assertions | Strict TLS transmission confirmed; zero injected plaintext assets exist. | P1 |
| TC-25 | As a registered user, I want to see a rating widget on my receipt so that I can optionally provide feedback | 1. Navigate to URL with `l=06R` and `ps=06R4OL0DACB0` 2. Assert Rating Widget wrapper exists | Feedback structural container exists on screen (no post attempts). | P2 |
| TC-26 | As a registered user, I want to access a Contact Us link so that I can reach support if needed | 1. Navigate to URL with `l=06R` and `ps=06R4OL0DACB0` 2. Click 'Contact Us' anchor element | Hyperlink destination triggers email client or dedicated support page context. | P2 |
| TC-27 | As a registered user, I want to see the operator logo and branding on my receipt so that I can verify authenticity | 1. Navigate to URL with `l=06R` and `ps=06R4OL0DACB0` 2. Check for PARKEE operator graphic logo | Image dependencies load natively without src routing traps. | P2 |
| TC-28 | As a registered user, I want my receipt ID to be clearly displayed so that I can verify it matches my requested transaction | 1. Navigate to URL with `l=06R` and `ps=06R4OL0DACB0` 2. Asserts string `06R4OL0DACB0` inside location text | Parameter ID matches visible content rendered to the user. | P1 |
| TC-29 | As a registered user, I want to see a consistent fee breakdown sum so that I can understand my parking charges | 1. Navigate to URL with `l=06R` and `ps=06R4OL0DACB0` 2. Assert Fee Breakdown Section container | Complete modular item list is available structurally inside the receipt wrapper. | P1 |
| TC-30 | As a registered user, I want the receipt to still load properly after refreshing the page so that I do not lose my context | 1. Navigate to URL with `l=06R` and `ps=06R4OL0DACB0` 2. Call `Reload Page` 3. Check for Total Amount element again | The document correctly rebuilds dynamic UI content on cache flushes without 404ing. | P2 |

### Robot Framework automation coverage

| Test ID | Automated | Notes |
|---------|-----------|--------|
| TC-01 to TC-15 | Yes | TC-16–18, TC-20–21 need mocks/network/concurrent setup |
| TC-19 | Yes | Page load time |
| TC-20 | No | High concurrent requests (use Pabot or separate script) |
| TC-21 | No | XSS requires receipt with script-like data |
| TC-22 to TC-30 | Yes | |

Run: `robot --outputdir reports automation-web/parkee/TestsSuites/`

---

## 3. Test Strategy

### What to automate

- **Happy path**: Open valid receipt, verify main sections and key data (TC-01, TC-02, TC-28, TC-29).
- **Negative URL/params**: Missing or invalid `l`/`ps`, empty, corrupted (TC-05–TC-08, TC-22, TC-23).
- **Performance**: Page load time (TC-19) via browser.
- **Security (automated checks)**: IDOR attempt (TC-09), HTTPS (TC-24), no sensitive data in DOM/URL (TC-11) where scriptable.

### What to remain manual

- **Visual/UX**: Layout, alignment, overlap (TC-12); mobile responsiveness (TC-13) (can be partially automated with screenshots).
- **Share/Download**: Real device share and file download (TC-14, TC-15).
- **Network conditions**: Offline, throttling (TC-16, TC-18) unless we have stable network simulation.
- **Accessibility**: Screen reader and keyboard flow (unless we add a11y automation).

### Risks in automation

- **Flakiness**: Network and backend latency; dynamic content or anti-bot.
- **Brittleness**: UI changes break locators; receipt data changes.
- **Environment**: Test data (valid/expired receipt IDs) may not be stable.
- **Rate limiting**: High concurrency or repeated runs may hit limits.

### How to keep tests stable

- Use **browser/UI** for user paths and data checks; keep assertions focused on visible behavior.
- **Explicit waits** and retries for dynamic elements; avoid fixed sleeps.
- **Stable selectors**: data-testid, stable IDs, or semantic structure; avoid fragile XPath.
- **Test data**: Dedicated test receipt IDs and locations; avoid production-only data.
- **Isolation**: Clean state per run; mock or stub where appropriate.
- **CI**: Run in consistent environment (Docker); tag flaky tests and fix or quarantine.

---

## 4. Automation Best Practices

### Avoiding flaky tests

- Use **explicit waits** (e.g. `Wait Until Element Is Visible`) instead of `Sleep`.
- Prefer **unique, stable locators** (data attributes, role-based).
- **Retry** critical checks (e.g. 2–3 times with backoff) for network-dependent steps.
- **Avoid time-sensitive assertions** (e.g. “current time”) or use relative checks.
- **Isolate tests**: no shared mutable state; each test can run alone.
- **Tag flaky** tests and fix or remove.

### Running tests in CI/CD

- **GitHub Actions**: Install Python, Robot, dependencies; run `robot --outputdir results automation-web/parkee/TestsSuites/`.
- **Artifacts**: Publish `report.html`, `log.html`, screenshots on failure.
- **Secrets**: Store base URL and test receipt IDs in GitHub Secrets or env.
- **Schedule**: Nightly or on release branches; smoke subset on every PR.

### Scaling automation

- **Parallel execution**: Pabot or split by tag/suite (e.g. `robot --include smoke` vs full).
- **Docker**: Same OS and browser version in CI and locally.
- **Grid**: Selenium Grid or cloud (BrowserStack, Sauce Labs) for multiple browsers.
- **Browser-focused**: Use UI tests for user flows; parallelize by tag or suite for speed.
