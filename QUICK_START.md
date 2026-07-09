# Foldz Build & Launch Quick Start

## Build Guide

### 1. Open Project
```bash
open /Volumes/My\ Shared\ Files/Apps/foldz/Foldz.xcodeproj
```

### 2. Configure Signing
1. Select **Foldz** target
2. Go to **Signing & Capabilities**
3. Check ✅ "Automatically manage signing"
4. Select your **Team**

### 3. Build
Press **⌘+B**

### 4. Run on Simulator
Select iPhone → Press **⌘+R**

---

## App Store Connect Setup

1. Go to https://appstoreconnect.apple.com
2. Create new app:
   - **Platform:** iOS
   - **Name:** Foldz
   - **Bundle ID:** com.foldz.app
   - **SKU:** foldz
   - **Category:** Finance

---

## Metadata (Copy-Paste)

### App Name
```
Foldz: Envelope Budget Planner
```

### Subtitle
```
Cash Stuffing & Budget Planner
```

### Keywords
```
sinking funds, zero based, budget, envelope, budgeting, money, spending, tracker, savings, Dave Ramsey, free, simple
```

### Description
```
Cash Envelope Budgeting, Digitized.

Foldz brings the proven "cash stuffing" method to your iPhone—all the awareness and control of physical envelopes, none of the hassle.

Why Foldz?

• Privacy-First: No bank sync, no data tracking, no cloud accounts. Your data stays on your device.
• Truly Free Core: Unlimited envelopes, manual tracking, and basic reports—100% free.
• Swipe to Budget: Unique swipe gesture makes spending feel intentional.

Envelope Budgeting Made Simple

Create custom spending categories for groceries, gas, dining, entertainment—whatever matters to you. Assign every dollar a job.

Premium: $29.99/year
- No ads
- CSV Export
- Custom themes

Perfect For:
- YNAB refugees tired of $109/year pricing
- Cash stuffers who want digital convenience

Download Foldz today—budget with intention.
```

---

## Pricing Setup (In-App Purchases)

Already configured: `Resources/FoldzSubscriptions.storekit`

### Products
| Product | Price | ID |
|---------|-------|-----|
| Monthly | $4.99/month | com.foldz.monthly |
| Yearly | $29.99/year | com.foldz.yearly |
| Lifetime | $79.99 one-time | com.foldz.lifetime |
