# Foldz — PRODUCT_TRUTH.md

> **Purpose:** Facts only. No marketing. The single source of truth for what Foldz
> actually is, does, costs, and may NOT claim. Verified against source code on
> 2026-08-11 (repo: `/Volumes/JC/projects/Apps/foldz`, tag v1.0.1, build 4).
>
> **Rule hierarchy:** If any strategy doc, brand bible, caption, or slide claims
> something that contradicts this file, THIS FILE WINS. Verified facts override
> clever copy. If a fact here is wrong, fix THIS file first, then audit
> downstream content.

---

## 1. Platforms

| Field | Truth |
|---|---|
| Platform | iOS (iPhone) only — SwiftUI app |
| Android | ❌ Does not exist. Never claim Android. |
| Web | ❌ Does not exist. Never claim web. |
| iPad | Not confirmed in scope (iPhone-first). Do not claim iPad-optimised. |
| App Store availability | Live on App Store Connect (v1.0.1 / build 4, TestFlight IN_BETA_TESTING). NOT available in Singapore. Primary markets: US, UK, CA, AU, NZ, IE. |

## 2. Core model

**Digital envelope budgeting.** Money is allocated to named envelopes
(e.g. Groceries, Fun, Eating Out, Birthdays). Spending draws down from a
chosen envelope. The envelope balance is the primary object — NOT a
transaction history, NOT a chart, NOT a net-worth dashboard.

| Mechanism | What it literally does |
|---|---|
| Envelope | Named bucket with a budgeted amount, color, icon, optional rollover, archivable |
| Transaction | Expense / income / transfer record attached to an envelope (or transfer source) |
| Budget period | Weekly, bi-weekly, or monthly reset. **Free tier = monthly only.** |
| Week start | Monday or Sunday. **Premium.** |
| Income | Tracked per period; recurring income auto-fills future periods |
| Transfer | Move money between envelopes ("Break Envelope" flow — reallocate rather than silently overspend) |
| Rollover | Optional: carry unused balance into the next period |
| Export | CSV of current-period transactions. **Premium.** |

## 3. Privacy & data (the moat — verified in code)

- **No bank sync.** There is no bank connection, no Plaid/MX/Yodlee, no
  transaction import, no account linking. Manual entry only. NEVER claim
  bank sync, auto-import, or transaction feeds.
- **No account system.** No sign-up, no login, no email, no profile.
- **No cloud.** All data lives on the device (local JSON persistence via
  `BudgetPersistence.swift`). No server, no sync, no backup to the cloud.
- **No network/telemetry SDKs.** Verified: zero imports of Firebase,
  Amplitude, Mixpanel, CloudKit, Alamofire, or any network framework.
- **Privacy Manifest** declares local-only data usage.
- **Consequence for copy:** "your data stays on your phone", "no account,
  no bank sync, nothing leaves your device" are TRUE and are the strongest
  trust claims. Everything beyond that needs verification first.

## 4. Pricing (IAP products in code)

| Product ID | Type | Notes |
|---|---|---|
| `com.foldz.monthly` | Auto-renewable subscription | "Start Premium for X/month" |
| `com.foldz.yearly` | Auto-renewable subscription | "Start Premium for X/year" |
| `com.foldz.lifetime` | Non-consumable | "Unlock Lifetime for X one-time" |

- Exact price points are configured in App Store Connect, not in source.
  The lifetime tier is the real economic engine (per brand docs); exact
  USD/GBP/AUD/etc. numbers must be read from ASC before any caption states
  a price.
- Free tier exists: monthly period only + no CSV export + no week-start
  choice. Envelope creation itself is NOT limited in code (verify before
  claiming a free-tier envelope count).
- Trial: brand docs reference a 7-day trial on annual — VERIFY in ASC
  before claiming.

## 5. Features — what exists today (verified in code)

- ✅ Create/edit/archive envelopes (name, amount, color, icon)
- ✅ Add expense / income / transfer transactions with notes
- ✅ Budget periods: weekly / bi-weekly / monthly (weekly+biweekly = premium)
- ✅ Week start Monday or Sunday (premium)
- ✅ Recurring income (auto-fill per period)
- ✅ Rollover per envelope
- ✅ Break Envelope / transfer between envelopes
- ✅ CSV export of current period (premium)
- ✅ Dark mode support
- ✅ Haptic feedback on key actions
- ❌ NO notifications / reminders / alerts (only haptic feedback)
- ❌ NO charts, graphs, pie charts, or spending reports
- ❌ NO bank sync / auto-import
- ❌ NO partner/family shared budgets or multi-user sync (CSV share only)
- ❌ NO web dashboard

## 6. Claims ALLOWED (safe, verified)

- "Envelope budgeting app for iPhone"
- "No bank sync. No account. Nothing leaves your device."
- "Your data stays on your phone"
- "Set an amount. See what remains. Draw down as you spend."
- "Decide what money is for before you spend it"
- "Manual, intentional, calm"
- "Works offline / no sign-up required"
- "Free tier available" (monthly period, core envelopes)

## 7. Claims NOT ALLOWED (hallucination ban-list)

- ❌ "Syncs with your bank / auto-imports transactions"
- ❌ "Works on Android / web"
- ❌ "Foldz saves you money" (it helps you see boundaries; it doesn't
  guarantee savings — any savings outcome is user behaviour, not a product
  guarantee)
- ❌ "Foldz teaches you to budget" (it constrains/visualises; it doesn't
  teach — per mechanism-truth rule)
- ❌ "Makes partner conversations easier" (it records the post-decision
  state; it doesn't mediate conversations)
- ❌ "Tracks what you bought" (it tracks which envelope money came from,
  not a purchase ledger)
- ❌ "Free" without qualification (premium exists; "free tier" or "free to
  start" is fine)
- ❌ Any stat from the Foldz Book research (payment shares, studies) until
  source-registered — research figures are NOT product facts
- ❌ "Reminders / notifications / alerts" — the app has none
- ❌ Any pricing number not read live from App Store Connect

## 8. Verification method (how to re-verify if this file gets stale)

```bash
cd /Volumes/JC/projects/Apps/foldz
# IAP product IDs
grep -n "case .*com.foldz" Sources/ViewModels/StoreManager.swift
# No network deps
grep -rniE "import (Firebase|Alamofire|Amplitude|Mixpanel|CloudKit|Network)" Sources/ --include="*.swift"
# Local JSON persistence
grep -rn "BudgetPersistence" Sources/ --include="*.swift" | head -5
# Version
grep -n "MARKETING_VERSION" project.yml
# Premium gates
grep -n "isPremium\|isLocked" Sources/Views/SettingsView.swift | head -20
```

**Update cadence:** every release. At minimum, re-check version + pricing +
any new features before each content batch that touches product claims.
