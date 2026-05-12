# Tour Merch — An App Clip Build-Along

> A working iOS App Clip + parent app pair, written in Swift 6 with strict concurrency complete. Built as the companion sample for **[Master of App Clips: A Tour Merch Build-Along](https://www.wesleymatlock.com/master-of-app-clips/)** on wesleymatlock.com.

A concertgoer walks up to the merch booth, scans an App Clip Code with their phone, picks a shirt size, taps **Buy with Apple Pay**, and walks away with a receipt. No app install. No account. No friction. Later, if they install the full app, the order they bought through the clip is already in their order history. That's the whole pitch for App Clips, and this repo is a small but realistic implementation of it.

---

## At a glance

| Aspect | Detail |
|---|---|
| iOS deployment target | 18.0 |
| Swift version | 6.0, strict concurrency `complete` |
| UI framework | SwiftUI, `@Observable`, `NavigationStack` |
| Payment | PassKit / Apple Pay (real sheet, mocked gateway) |
| Cross-target storage | UserDefaults via an `actor`, in an App Group container |
| Visual theme | 72 Seasons palette (charred ink, flame red, amber) |

---

## What's in here

- **`TourMerchClip`** — the App Clip target. One focused task: pick a shirt, check out with Apple Pay. Bound to a 10 MB compressed binary budget.
- **`TourMerch`** — the parent iOS app. Two tabs: a catalog of tour stops and merch, and an order history surfaced from the App Group container the clip writes to.
- **`Shared/`** — models, catalog, App Group store, Apple Pay handler, theme. Included in both targets directly (not via a Swift package — see [Notable patterns](#notable-patterns) for why).

---

## Quick start

```bash
git clone https://github.com/wesleymatlock/Clip-App-Blog.git
cd Clip-App-Blog
open Clip-App-Blog.xcodeproj
```

Configure signing (next section), pick the `TourMerchClip` scheme, Cmd+R. The scheme is preconfigured to fake an App Clip Code scan, so the clip launches into a real invocation flow on first run.

---

## One-time setup

### Signing

Both targets need a development team to satisfy entitlements. For simulator-only work, you can set Signing to **"Sign to Run Locally"** on both targets without a paid developer account.

### Capabilities

Open each target's **Signing & Capabilities** tab and confirm:

| Target | Capability | Identifier |
|---|---|---|
| `TourMerch` | App Groups | `group.net.insoc.tourmerch` |
| `TourMerch` | Apple Pay | `merchant.net.insoc.tourmerch.demo` |
| `TourMerch` | Associated Domains | `applinks:tourmerch.example` |
| `TourMerchClip` | App Groups | `group.net.insoc.tourmerch` |
| `TourMerchClip` | Apple Pay | `merchant.net.insoc.tourmerch.demo` |
| `TourMerchClip` | Associated Domains | `appclips:tourmerch.example` |
| `TourMerchClip` | Parent Application Identifiers | `$(AppIdentifierPrefix)net.insoc.tourmerch` |

Register the App Group, merchant ID, and associated domain in your Apple Developer account — or change all identifiers throughout the project to ones you already own.

### Apple Pay test card (simulator)

In the Simulator menu: **Features → Apple Pay → Add Test Cards**. Without at least one card in Wallet, `PKPaymentAuthorizationController.canMakePayments()` returns `false` and the sheet won't render.

### App icons

The repo doesn't ship app icon PNGs. Drop a 1024×1024 PNG (opaque, no transparency, no rounded corners — iOS rounds it for you) at each of these paths:

- `TourMerch/Assets.xcassets/AppIcon.appiconset/AppIcon.png`
- `TourMerchClip/Assets.xcassets/AppIcon.appiconset/AppIcon.png`

The build emits warnings until these exist.

---

## Running the clip

The `TourMerchClip` scheme has `_XCAppClipURL` preconfigured to:

```
https://tourmerch.example/show/2026-08-14-msg?shirt=72-seasons-tour
```

This simulates an App Clip Code scan, letting you run the clip from Xcode without deploying an `apple-app-site-association` file. To exercise other invocation contexts, edit the scheme's environment variable.

| URL query | Result |
|---|---|
| `?show=2026-08-14-msg&shirt=72-seasons-tour` | MSG, 72 Seasons tee, all sizes |
| `?show=2026-08-17-fenway&shirt=ride-the-lightning-vintage` | Fenway, Ride the Lightning, M/L/XL only |
| `?show=2026-08-22-soldier&shirt=master-of-puppets-glow` | Soldier Field, Master of Puppets glow tee |
| *(empty)* | Falls back to first stop + first shirt |
| Unknown IDs | Same fallback — never crashes |

The clip flow: shirt screen → size picker → **Buy with Apple Pay** → PassKit sheet → authenticate (Simulator: **Features → Face ID → Matching Face**, or `⌘⌥M`) → receipt screen with install prompt.

## Running the parent app

After completing one or more orders in the clip, switch to the `TourMerch` scheme and run on the same simulator. The parent app reads from the same App Group container, so orders surface immediately in the **Orders** tab.

For a richer history shot, run the clip three times with different `_XCAppClipURL` values so multiple orders accumulate before opening the parent app.

---

## Project structure

```
Clip-App-Blog/
├── Clip-App-Blog.xcodeproj/             # Open this in Xcode
├── README.md
├── Shared/                              # Compiled into both targets
│   ├── Branding/MetallicaTheme.swift    # Color tokens, fonts
│   ├── Catalog/MerchCatalog.swift       # Static tour stops + shirts
│   ├── Models/
│   │   ├── Order.swift                  # Sendable, Codable order record
│   │   ├── Shirt.swift                  # SKU, name, sizes, price
│   │   └── TourStop.swift               # Date, city, venue
│   ├── Payment/ApplePayHandler.swift    # @MainActor PassKit coordinator
│   └── Storage/SharedOrderStore.swift   # actor — App Group UserDefaults
├── TourMerch/                           # Parent app target
│   ├── Assets.xcassets/                 # App icon, accent, shirt art
│   ├── Resources/
│   │   ├── Info.plist
│   │   └── TourMerch.entitlements
│   ├── TourMerchApp.swift
│   └── Views/
│       ├── ContentView.swift            # Tab bar + catalog
│       └── OrderHistoryView.swift       # Reads App Group
└── TourMerchClip/                       # App Clip target
    ├── Assets.xcassets/                 # App icon, shirt art (clip-sized)
    ├── Invocation/
    │   └── InvocationContext.swift      # NSUserActivity.webpageURL parser
    ├── Resources/
    │   ├── Info.plist                   # NSAppClip block
    │   └── TourMerchClip.entitlements
    ├── TourMerchClipApp.swift           # @main + onContinueUserActivity
    └── Views/
        ├── CheckoutView.swift           # Receipt + SKOverlay install prompt
        ├── ClipRootView.swift           # NavigationStack root
        └── ShirtDetailView.swift        # Buy screen + CheckoutViewModel
```

---

## Notable patterns

### Apple Pay under Swift 6

`PKPaymentAuthorizationController` is a pre-concurrency API that delivers callbacks from a non-isolated context. `ApplePayHandler` is `@MainActor`-isolated for its present/dismiss flow, with the delegate methods marked `nonisolated` and hopping back to the main actor via `Task { @MainActor [weak self] in … }`.

The continuation is single-flight:

- `presentPayment` early-returns `.failed` if one is already in progress — concurrent calls no longer overwrite the stored continuation.
- `withTaskCancellationHandler` wraps the continuation so it resumes with `.userCancelled` if the calling task is cancelled (clip backgrounded, view torn down).
- `resumeIfPending` guards against `paymentAuthorizationControllerDidFinish` firing after a successful `didAuthorizePayment` — a real race that would otherwise crash with "resumed twice."

### App Group as an actor

`SharedOrderStore` wraps `UserDefaults(suiteName:)` in an `actor`. The actor boundary is load-bearing — `UserDefaults` isn't thread-safe under concurrent writes — so this is real isolation, not decorative. If the App Group entitlement is misconfigured, `init` `fatalError`s rather than silently falling back to `.standard`. A silent fallback would persist orders into the wrong container in one target and "lose" them in the other — a shipping defect that's nearly impossible to diagnose after the fact.

### Invocation as a Sendable value type

`InvocationContext` is a `Sendable` value type that parses query params from `NSUserActivity.webpageURL` into typed properties. URL plumbing lives in this one file; the rest of the app sees `TourStop` and `Shirt` references resolved via `MerchCatalog`. Unknown IDs resolve to `nil`, and `ClipRootView` shows a `ContentUnavailableView` rather than crashing — bad scans degrade gracefully.

### View model isolation

`CheckoutViewModel` and `OrderHistoryViewModel` are `@MainActor @Observable`, owned by their views via `@State`. All model types crossing the actor boundary into `SharedOrderStore` are `Sendable` value types. No `Task.detached`, no `@unchecked Sendable`, no `nonisolated(unsafe)`.

### Why `Shared/` is a folder, not a Swift package

App Clips have a 10 MB compressed binary budget. SPM package resolution adds non-trivial overhead — duplicated symbol tables, framework wrappers, and (depending on configuration) entire copies of dependencies that wouldn't be there in a target-membership setup. For a small shared layer like this one, target membership compiles each file once per target without the framework tax. For a real production app with significant shared code, a binary framework or careful SPM use makes sense. For a 600-line demo, target membership is correct.

---

## Related reading

- The blog post: [Master of App Clips: A Tour Merch Build-Along](https://www.wesleymatlock.com/master-of-app-clips/)
- Apple's [App Clips Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/app-clips)
- The [App Clip Code Generator](https://developer.apple.com/app-clips/) for producing the scannable codes
- [Configuring an App Clip's launch experience](https://developer.apple.com/documentation/app_clips/configuring_your_app_clip_s_launch_experience)

---

## Disclaimer

This is sample code. Metallica is used as a thematic placeholder for the t-shirt designs in the demo; nothing here is affiliated with, licensed by, or endorsed by the band, their label, or their merch operation. Tour dates, venues, and SKUs are fictional. Replace any of it with your own brand before shipping anything.

---

## License

MIT. Use, copy, and modify freely. Provided as-is with no warranty.
