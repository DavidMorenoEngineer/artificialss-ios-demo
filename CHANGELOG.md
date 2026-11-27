# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [1.0.0] — 2026-11-27

### Added
- Native iOS app (SwiftUI) for the **Portfolio** section of [artificialss.ai](https://artificialss.ai): the
  nine products of the lab — Lettras.org, Papasar.cr, Antiquantum.eco, CryptoAlly.dev, Leyreal.com, LeyReal API,
  Marca.eco, Data Engineering & Automated Data Sourcing and Linguistic Audit — with the site's descriptions,
  stacks, topics and release status.
- Search over name, descriptions, highlights, stack and topics; filter chips by area (Education, Conservation,
  Fintech, Legal, Data, Language) and by status (Live, Live Beta, Open Beta, Alpha, Coming Soon, Available).
- Product page: story, highlights, stack, status, the lab's four Ethical AI commitments, **View project** (opens
  the real site through the `openURL` dependency) and a full-screen editorial presentation.
- **Request a demo / Contact the lab** sheet with live validation, sent through a mocked `ContactClient`
  (no network) and confirmed with a toast that the reducer dismisses after three seconds.
- Adaptive layout for iPhone and iPad from one codebase: a navigation stack on compact width, a
  `NavigationSplitView` (list + product) on regular width, and a product page that switches between one and two
  columns based on the width it is given.
- Light and dark appearance from the site's design tokens (cream / warm charcoal, forest green, plum, orange).
- The Composable Architecture (1.26.2): `PortfolioFeature`, `ProductDetailFeature` and `ContactFeature` reducers;
  `PortfolioClient` and `ContactClient` dependency clients that hold all the mock data.
- `TestStore` unit tests (loading, failure and retry, search, area and status filters, iPad selection, deep
  links, opening the product URL, form validation, sending, toast timing with a `TestClock`, cancellation on pop).
- `ArtificialssDemoUITests` scripted tours for iPhone and iPad, recorded to GIF/MP4 with `tool/record_demo.sh`.
- XcodeGen `project.yml` and a GitHub Actions workflow that builds and tests on an iPhone simulator.
