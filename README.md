# Foldz

**Envelope Budgeting for iPhone**

A minimal, privacy-first iPhone app that digitizes the cash envelope budgeting method. No bank connections. No accounts. No cloud sync.

## Features

- 📦 **Create Envelopes** - Name, color-code, and set budget amounts
- 💰 **Add Income** - Allocate to "Ready to Assign" pool
- 📋 **Log Expenses** - Quick 3-tap transaction logging
- 🔄 **Rollover Leftovers** - Per-envelope toggle for carryover
- 📊 **Budget Periods** - Monthly, bi-weekly, or weekly
- 🔒 **Privacy by Design** - All data stored locally on device

## Getting Started

### Prerequisites

- Xcode 15.0+
- iOS 16.0+

### Setup

1. Clone the repository
2. Open `Foldz.xcodeproj` in Xcode
3. Build and run on simulator or device

### Project Generation

This project uses [XcodeGen](https://github.com/yonaskolb/XcodeGen) for project generation. To regenerate the project:

```bash
brew install xcodegen
cd foldz
xcodegen generate
```

## Architecture

```
Sources/
├── App/              # App entry point
├── Models/           # Data models (Envelope, Transaction, BudgetPeriod)
├── ViewModels/       # Business logic (BudgetStore)
└── Views/            # SwiftUI views
Resources/
└── Assets.xcassets/  # App icons and colors
```

## Pricing

- **2-week:** $4.99
- **Monthly:** $9.99
- **Yearly:** $29.99

Free tier includes all core features. Premium adds themes and export.

## License

MIT
