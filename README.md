# Artificialss — iOS demo

[![CI](https://github.com/DavidMorenoEngineer/artificialss-ios-demo/actions/workflows/ci.yml/badge.svg)](https://github.com/DavidMorenoEngineer/artificialss-ios-demo/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Swift](https://img.shields.io/badge/SwiftUI-F05138?logo=swift&logoColor=white)](https://developer.apple.com/swiftui/)
[![TCA](https://img.shields.io/badge/The%20Composable%20Architecture-1.26-black)](https://github.com/pointfreeco/swift-composable-architecture)
[![Platforms](https://img.shields.io/badge/iPhone%20%C2%B7%20iPad-000000)](https://developer.apple.com/ios/)

A native iOS app that re-creates the **Portfolio** section of [artificialss.ai](https://artificialss.ai) — the
applied-AI lab's catalog of products — as a searchable, filterable product list, a full product page and a
"Request a demo" form. Built with **SwiftUI** and **The Composable Architecture** (reducers and dependency
clients), in light and dark mode, from one codebase laid out for **iPhone and iPad**.

Built by [David Moreno](https://github.com/DavidMorenoEngineer). Sibling demos of the same section:
[artificialss-flutter-demo](https://github.com/DavidMorenoEngineer/artificialss-flutter-demo) (Flutter) and
[artificialss-maui-demo](https://github.com/DavidMorenoEngineer/artificialss-maui-demo) (.NET MAUI).

> **Demo app.** Product names, descriptions, stacks and status are taken from the public artificialss.ai
> website; colours come from its design system. There is no backend and no credentials: the catalog is served by
> a mock client and the contact form never leaves the device. **View project** opens the product's real site.

## Portfolio on iPhone

Cards with the product's summary, stack and status; area and status chips; search — and a product page that
pushes onto the stack.

| List | Filter — Alpha | Search — "rust" | Product | Request a demo | Full screen |
|:----:|:--------------:|:---------------:|:-------:|:--------------:|:-----------:|
| <img src="docs/screenshots/iphone-list.png" width="150"> | <img src="docs/screenshots/iphone-filter-alpha.png" width="150"> | <img src="docs/screenshots/iphone-search.png" width="150"> | <img src="docs/screenshots/iphone-detail.png" width="150"> | <img src="docs/screenshots/iphone-contact.png" width="150"> | <img src="docs/screenshots/iphone-fullscreen.png" width="150"> |

Dark mode follows the system:

| Filter — Conservation | Product |
|:---------------------:|:-------:|
| <img src="docs/screenshots/iphone-dark-list.png" width="150"> | <img src="docs/screenshots/iphone-dark-detail.png" width="150"> |

## Portfolio on iPad

The same screens in a split view: product list on the left, product page on the right.

| Split view | Request a demo | Full screen | Dark |
|:----------:|:--------------:|:-----------:|:----:|
| <img src="docs/screenshots/ipad-split.png" width="220"> | <img src="docs/screenshots/ipad-contact.png" width="220"> | <img src="docs/screenshots/ipad-fullscreen.png" width="220"> | <img src="docs/screenshots/ipad-dark-split.png" width="220"> |

Screenshots are native-resolution captures from the iPhone 17 Pro and iPad Pro 13-inch (M5) simulators (iOS 26.5),
made with the launch arguments below and `xcrun simctl io <device> screenshot`, with the status bar set to 9:41.

## What's in it

| Site | App |
|------|-----|
| Portfolio product cards | Searchable product list (name, descriptions, highlights, stack, topics) |
| Product areas and release badges | Filter chips by **area** (Education · Conservation · Fintech · Legal · Data · Language) and **status** (Live · Live Beta · Open Beta · Alpha · Coming Soon · Available) |
| Product sections on /portfolio | Product page: story, highlights, stack and topics, status, **View project** (real URL, through a dependency) |
| "Ethical AI Labs" on the home page | The four Ethical AI commitments on every product page |
| /contact proposal form | **Request a demo / Contact the lab** sheet with validation and a mocked client |

The nine products: **Lettras.org**, **Papasar.cr**, **Antiquantum.eco**, **CryptoAlly.dev**, **Leyreal.com**,
**LeyReal API**, **Marca.eco**, **Data Engineering & Automated Data Sourcing** and **Linguistic Audit**.

## Adaptive by design

Layout follows the space the view is given, not the device model, so it also holds up in iPad split-screen
and Slide Over.

| Where | Decided by | Result |
|-------|------------|--------|
| App shell | `horizontalSizeClass` | **Compact** → `NavigationStack` with the list as the root. **Regular** → `NavigationSplitView`: product list on the left, product page on the right |
| Product page | Measured content width (`onGeometryChange`) | **≥ 760 pt** → two columns (identity and stack beside the story, highlights and commitments). Narrower → one column |
| Tags | A custom `Layout` (`FlowLayout`) | Wraps onto new rows at any width |
| Full-screen product | `horizontalSizeClass` | Larger type and margins on iPad; scrolls on small phones |
| Appearance | Dynamic `UIColor` tokens | Light (warm cream) and dark (warm charcoal) from the site's `globals.css`, following the system setting |
| Typography | Dynamic Type text styles | Bold, tightly tracked SF for display (the site uses Space Grotesk), SF for body (the site uses Inter) |

## Architecture

The Composable Architecture: state, actions and a reducer per feature; side effects only through **dependency
clients**.

```
ArtificialssDemo/
├── App/             # ArtificialssDemoApp (store + title styling), DemoOptions (launch flags for screenshots)
├── Theme/           # AX design tokens (light + dark, from the site), fonts, how areas and statuses look
├── Domain/          # Product, Area, Status, Highlight, Commitment, ContactRequest — plain Sendable values
├── Clients/         # PortfolioClient, ContactClient — all mock data lives here
├── Components/      # LogoMark, MonogramTile, StatusBadge, TagChip, FlowLayout, SearchField, Toast, buttons
└── Features/
    ├── Portfolio/
    │   ├── PortfolioFeature.swift      # list state: phase, query, area + status filters, StackState path, @Presents detail
    │   ├── ProductDetailFeature.swift  # one product: full screen, View project (openURL), contact sheet, toast
    │   ├── PortfolioView.swift         # size-class switch → stack (iPhone) or split view (iPad)
    │   ├── ProductDetailView.swift     # adaptive product page, Ethical AI card, full-screen presentation
    │   └── ProductCard.swift           # phone card, iPad row, filter chips
    └── Contact/
        ├── ContactFeature.swift        # form state, validation, send, delegate back to the product
        └── ContactView.swift           # the sheet
```

- **Clients own the data.** `PortfolioClient` and `ContactClient` are `@DependencyClient` structs. The catalog
  lives in `PortfolioClient.mockProducts`; `liveValue` is the mock with a realistic delay, `previewValue` is
  instant, and `testValue` is unimplemented, so a test fails unless it overrides the client. A real API client
  replaces `liveValue` and nothing else changes.
- **Opening a URL is a dependency too.** "View project" goes through TCA's `openURL` dependency, so a test can
  assert which URL would open without leaving the app.
- **Reducers are pure.** Products are stored once; search and filtering are derived from state, so there is
  nothing to keep in sync. Form validation is a computed property of `ContactFeature.State`.
- **Navigation is state.** The iPhone stack is driven by `StackState<ProductDetailFeature.State>`, the iPad
  detail pane and the contact sheet by `@Presents`. Each product page is a real child feature with its own
  effects, cancelled when it is popped. The form reports back with a delegate action; the product page closes
  it and shows the confirmation.
- **Loading, failure and empty states** are modelled (`Phase`), with a retry action and a "Clear filters" action.

## Tech stack

| Concern | Choice |
|---------|--------|
| UI | SwiftUI (iOS 17+), `NavigationSplitView`, a custom `Layout`, `onGeometryChange` width measurement |
| State | The Composable Architecture 1.26 — `@Reducer`, `@ObservableState`, `BindableAction`, `@Presents`, `StackState` |
| Side effects | Dependency clients (`swift-dependencies`), `openURL`, `continuousClock` for the toast |
| Concurrency | `async`/`await`, `Sendable` values |
| Project | [XcodeGen](https://github.com/yonaskolb/XcodeGen) — `project.yml` is the source of truth |
| Tests | XCTest + `TestStore`, `TestClock`; an XCUITest tour |

## Tests

```shell
xcodegen generate
xcodebuild test -project ArtificialssDemo.xcodeproj -scheme ArtificialssDemo \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -skipMacroValidation -skipPackagePluginValidation
```

Unit tests run against the mock clients (the `ArtificialssDemoTests` target):

- **Catalog** — the nine products from the site, unique ids, https URLs.
- **Loading** — the list is filled from `PortfolioClient`; a throwing client shows the friendly message and
  "Try again" recovers; reloading keeps open pages and their toast.
- **Search and filter** — matching on name, description, highlights, stack and topics; area and status filters
  alone and combined with search; clearing; only statuses present in the catalog get a chip.
- **Navigation** — iPad selection and replacement, first product shown in the split view, deep links (product,
  full screen, contact form), unknown ids ignored.
- **Product page** — "View project" opens the product's URL through `openURL`; "Request a demo" presents the
  form; cancelling closes it; full screen opens and closes.
- **Contact form** — errors appear only after the first submit and clear as the user types; email validation;
  the request is trimmed; a failing client keeps the form open with a message; success closes the form and shows
  a toast that is dismissed after three seconds on a `TestClock`, and popping the page cancels that timer.

The `ArtificialssDemoUITests` target holds the scripted tours used for the videos (iPhone and iPad; each skips on
the other idiom).

## Run it

Requires Xcode 16.3+ and [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```shell
xcodegen generate
open ArtificialssDemo.xcodeproj      # run on an iPhone or iPad simulator
```

The app accepts launch arguments that put it in a specific state — this is how the screenshots are made:

| Argument | Effect |
|----------|--------|
| `-demoProduct lettras` | Open a product (`lettras`, `papasar`, `antiquantum`, `cryptoally`, `leyreal`, `leyreal-api`, `marca`, `data-engineering`, `linguistic-audit`) |
| `-demoImmersive` | …and open the full-screen presentation |
| `-demoContact` | …and open the "Request a demo" form |
| `-demoArea conservation` | Apply an area filter (`education`, `conservation`, `fintech`, `legal`, `data`, `language`) |
| `-demoStatus alpha` | Apply a status filter (`live`, `live-beta`, `open-beta`, `alpha`, `coming-soon`, `available`) |
| `-demoQuery rust` | Type a search |
| `-demoScrollTo cryptoally` | Scroll a card up under the top bar |

(Debug builds only.) Switch appearance with `xcrun simctl ui <device> appearance dark|light`.

```shell
xcrun simctl launch booted ai.artificialss.iosdemo -demoProduct cryptoally -demoImmersive
xcrun simctl io booted screenshot docs/screenshots/example.png
```

### Build notes

- **One package dependency.** `project.yml` links only `ComposableArchitecture` (pinned to 1.26.2); its
  modules (`Dependencies`, `CasePaths`, `ConcurrencyExtras`, …) come with it. The test target uses them through
  the host app. TCA 1.26 needs Swift 6.1 or later (Xcode 16.3+); the project is verified with Xcode 26.6.
- **`-skipMacroValidation`** is required on the command line because TCA ships Swift macros.
- If a build fails to link after changing packages, delete `DerivedBuild` / DerivedData and build again.

Demo code (launch arguments, scroll helper) is compiled only in Debug.

### Demo videos

`tool/record_demo.sh <udid> <phone|pad>` records a scripted tour (`ArtificialssDemoUITests`) on one simulator
and writes `docs/videos/demo-<phone|pad>.mp4` and `.gif`, trimmed with ffmpeg. It refuses to run if another
simulator is booted. No videos are committed yet.

## License

MIT — see [LICENSE](LICENSE). Copyright (c) 2026 David Moreno. "Artificialss", the logo and the product names
belong to Artificialss.
