# Build Checklist - Foldz

## Pre-Build (J needs to do)

- [ ] Open Xcode project: `open "/Volumes/My Shared Files/Apps/foldz/Foldz.xcodeproj"`
- [ ] Select development team in Signing & Capabilities
- [ ] Bundle ID confirmed: Check project.yml

## Build Steps

1. Select "Foldz" scheme
2. Select your device/simulator
3. ⌘+B to build
4. Check console for errors

## If Build Fails

### Common Issues

| Error | Fix |
|-------|-----|
| "Signing not found" | Set development team in project settings |
| "StoreKit not found" | Verify StoreKit configuration |
| "Missing module" | Check SPM dependencies resolved |

### Quick Fix Commands

```bash
# Regenerate project
cd "/Volumes/My Shared Files/Apps/foldz"
xcodegen generate

# Clean build folder
# In Xcode: Product → Clean Build Folder (⌘+Shift+K)
```

## After Successful Build

1. **Archive:** Product → Archive (⌘+⇧+E)
2. **Upload:** Window → Organizer → Distribute App
3. **Submit:** Upload to App Store Connect

## App Store Connect Setup

Before uploading, ensure:
- [ ] App created in App Store Connect
- [ ] Bundle ID registered
- [ ] Privacy policy URL added
- [ ] IAP products created:

### IAP Products Setup
| Product ID | Type | Price |
|------------|------|-------|
| com.foldz.monthly | Auto-Renewable | $4.99/month |
| com.foldz.yearly | Auto-Renewable | $29.99/year |
| com.foldz.lifetime | Non-Consumable | $79.99 one-time |

## Estimated Timeline
- Build: 2-5 minutes
- Upload: 5-10 minutes
- Review: 24-48 hours

---

**Total time to App Store: ~30 minutes once J starts**
