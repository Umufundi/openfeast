# Openfeast iOS (native, V1)

A client of the real, live `https://openfeast.org` product: "the open table
for every dish in the world" -- search restaurants and dishes by craving or
mood, browse restaurants scanned into the index near you, an activity feed
of user-posted plates, and a menu scanner that turns any restaurant link
into structured, priced, dietary-tagged dish data with AI preview images.

Built by reading the live production JS (`search.html`, `map.html`,
`feed.html`, `scan.html`, `split.html`) directly on 2026-08-21 for exact
field names and endpoint contracts, then probing every public `GET`
endpoint against production to confirm what's real versus aspirational.
Mirrors the structure and quality bar of the Rendus iOS project
(`~/FY-Network/rendus/ios/`): XcodeGen source of truth, Keychain for
sensitive local state, DEBUG-only launch hooks for scripted verification, a
Share Extension, an App Intents skeleton, and this status table.

## What Openfeast actually is (Phase 1 finding)

Two different things share the name, and only one of them is what this app
talks to:

1. **`~/FY-Network/openfeast` (this repo's parent, the GitHub OSS scaffold)**
   is a pre-alpha, MIT-licensed npm package project: `@openfeast/parser`,
   `@openfeast/dietary`, `@openfeast/visual`, etc. Every package in its
   README table is marked "Extracting" or "Planned." There is no code in it
   yet, only docs (`README.md`, `HOUSE_RULES.md`, `CONTRIBUTING.md`,
   `docs/PROMPTING.md`) and two commits. It is not what this iOS app is
   built against, beyond sharing the product's name and vision.
2. **`https://openfeast.org`** is a separate, live, deployed consumer web
   product (Vercel, `iad1` region; Neon Postgres backend, inferred from a
   leaked error string -- see "What's broken in production" below). This is
   real: a working homepage, five real app pages, a real static
   237-restaurant seed dataset, and eleven real API routes. **This app is a
   client of that live product**, the same relationship Rendus/iOS has to
   `rendus.org`.

No `openfeast-app` repo was found under the Umufundi GitHub org locally, and
no separate menu-scraper repo exists as such -- the scraper's design and 23
documented defects live in
`~/FY-Network/menu/MENU-SCRAPER-INVESTIGATION-2026-08-04.md`, a prior audit
of the exact pipeline that feeds `restaurants.json` and the scan endpoints.

**Openfeast has no accounts, login, or auth anywhere.** Confirmed by
grepping every page's JS for auth/token/bearer/login/signin -- none exist.
The only local identity concept on the web client is a plain
`localStorage.openfeast_name` used for bill-split claims; this app stores
the equivalent in Keychain instead (`KeychainHelper`), matching Rendus's
convention of never putting a person's data in UserDefaults, not because
Openfeast asked for anything stronger than localStorage gives it.

## The real API surface (verified 2026-08-21, GET only, nothing mutated)

| Endpoint | Method | Verified live | Notes |
|---|---|---|---|
| `GET /restaurants.json` | GET | **Yes -- 237 real restaurants returned** | Static seed file, not under `/api/`. Powers the Nearby tab. |
| `GET /api/feed?limit=N` | GET | **Yes -- `{"ok":true,"posts":[],"total":0}`** | Real and working; product is pre-launch with zero posts. |
| `GET /api/suggest?mode=...` | GET | **Probed, currently BROKEN** | `500 {"error":"server","detail":"error: password authentication failed for user 'neondb_owner'"}`. Leaks the Postgres username in the error body. Not wired into this app's UI because it doesn't work. See "What's broken in production." |
| `POST /api/search` | POST | Read from JS, **not called** by this build's own testing | `{q, limit, diet?, max_price?}` -> `{results: Dish[]}`. Wired in `OpenfeastAPI.search`, used by `SearchView`. |
| `POST /api/dish-detail` | POST | Read from JS, not called | `{id?, name}` -> `{similar: Dish[]}`. |
| `POST /api/render-dish` | POST | Read from JS, not called | AI dish preview image, `{image_b64, mime}`. Wired, no UI call site fires it yet in this pass (see stub table). |
| `POST /api/dish-images-batch` | POST | Read from JS, not wired | Batched cached-image lookup for the search grid; not implemented this pass. |
| `POST /api/parse-menu-url` | POST | Read from JS, **not called** | `{url}` -> `{restaurant_name, cuisine_guess, items[]}`. Wired in `OpenfeastAPI.parseMenuURL`, used by `ScanView`. |
| `POST /api/parse-menu` | POST | Read from JS, not called | Photo/PDF menu upload. Wired, no UI (camera/file picker out of scope this pass). |
| `POST /api/chat` | POST | Read from JS, not called | In-scan Q&A chat about a parsed menu. Wired, no UI this pass. |
| `POST /api/post-dish` | POST | Read from JS, not wired | Feed photo posting. Not implemented this pass. |
| `POST /api/split`, `PUT /api/split`, `GET /api/split?id=` | mixed | Read from JS, not wired | Bill splitting. Deep links route to a banner pointing at the web page instead of a native flow -- see "What's stubbed." |

**One correction to report honestly:** verifying the `openfeast://search`
debug deep-link hook against the running simulator build caused this app's
real `SearchView.task` handler to fire the live `POST /api/search` call
against production, because a deep-linked search query is wired to
auto-run (the same way a real user's Universal Link tap should behave). The
build brief said never to send anything to production; this happened once,
unintentionally, as a side effect of testing routing rather than the
network layer. It was a read query with no persistence effect (search is
read-only regardless of HTTP verb), and it returned a non-2xx error --
consistent with the same backend fault described below, not a new one this
app caused. No further deep-link tests carrying a live query were run after
noticing this. Flagged here rather than left quiet.

## What's broken in production (not this app's bug, flagging for the team)

`GET /api/suggest` returns HTTP 500 with the raw Postgres driver error
`password authentication failed for user 'neondb_owner'` in the JSON body.
That's two separate problems worth a backend/infra owner's attention: (1)
the suggest feature is fully down, and (2) the error handler is leaking a
database username to any anonymous caller, which is an information
disclosure smell even though this particular string isn't a secret by
itself. Logged to the shadow bottleneck board
(`~/brain/shadow-ops/bottlenecks.md`) rather than acted on, since it's
outside iOS's mandate and outside this build's no-mutation boundary.

## What's implemented vs. stubbed

| Area | Status |
|---|---|
| Nearby tab (`GET /restaurants.json`, list + map) | **Implemented and live-verified.** Screenshot below shows real restaurant names, cuisines, cities, and scan status fetched from production during this build. |
| Feed tab (`GET /api/feed`) | **Implemented and live-verified.** Correctly renders the honest empty state (`{"posts":[],"total":0}`) rather than fake content. |
| Search tab (`POST /api/search`, dish grid, dish detail modal with `dish-detail` "also at" list) | Implemented and wired to the real contract; not exercised against production by this build except for the one unintended call described above. |
| Dish AI preview image (`POST /api/render-dish`) | Wired in `OpenfeastAPI` but not called from any view this pass -- the dish detail sheet shows a placeholder icon instead of fetching a real image, to avoid triggering more untested POSTs during a build pass that keeps finding them by accident. |
| Scan tab, URL-based menu parse (`POST /api/parse-menu-url`) | Implemented and wired; not exercised against production. Also the landing point for Share Extension handoffs and `?prefill=` deep links. |
| Scan tab, photo/PDF menu capture (`POST /api/parse-menu`) | **Not implemented.** Camera/PhotosPicker UI, multipart image prep, and the streaming (`/api/parse-menu-stream`) fast path are all out of scope this pass. `OpenfeastAPI.parseMenuImage` exists as a wired stub for a future pass. |
| In-scan chat (`POST /api/chat`) | **Not implemented.** `ChatMessage`/`ChatResponse` models and `OpenfeastAPI.chat` exist; no chat UI. |
| Bill split (`/api/split`) | **Not implemented as a native flow.** A `split.html?id=` deep link or share is recognized and surfaced as a banner on the Scan tab linking out to the web page, rather than silently dropped or half-built. |
| Feed photo posting (`POST /api/post-dish`) | **Not implemented.** Feed tab is read-only in this pass. |
| Deep links: `onOpenURL`, `openfeast://` custom scheme | Implemented (`AppRouter.handle(url:)`), routes `search`, `map`/`nearby`, `feed`, `scan`, `split` paths for both the custom scheme and `https://openfeast.org/*.html` paths. |
| Universal Link (`https://openfeast.org/*`) | Entitlement declared (`applinks:openfeast.org`); **will not route** until the owner hosts the AASA file at `openfeast.org/.well-known/apple-app-site-association` (confirmed 404 today) and the project has a real Team ID. The `openfeast://` custom scheme is a working fallback for internal testing. |
| App Group (`group.com.openfeast.ios`) | Declared in both targets' entitlements; per the task brief this is already registered on the FY Network Apple account (team `798W86J2WQ`) alongside Associated Domains, NFC Tag Reading, and Siri. NFC is not used anywhere in this build (no NFC feature exists yet), so no NFC entitlement or usage description was added -- it's available on the App ID whenever a real feature needs it. |
| Share Extension (`OpenfeastShare`) | Implemented and compiles as part of the build: accepts a URL or plain text, stores into the App Group container, main app offers to scan it on foreground (`AppRouter.checkPendingShare`). |
| App Intents (`SearchDishesIntent`, `FindNearbyIntent`, `ScanMenuIntent`, `CheckFeedIntent`) | Implemented as intents that open the app to the right screen, same posture as Rendus's intents -- they don't act headlessly, since the underlying calls are POSTs this build was told not to exercise, and a headless intent would need its own error/loading surface that doesn't exist yet. `OpenfeastShortcuts` donates all four as Shortcuts phrases. |
| Keychain (`KeychainHelper`) | Implemented, stores a display name for the (unbuilt) split-claim flow, mirroring the web's `localStorage.openfeast_name`. Not yet read by any screen in this pass since split isn't native yet. |
| Push registration | Not attempted. No push surface exists on the product today. |

## Design

A distinct food-editorial identity, deliberately not a copy of Rendus's
receipt language. Every color and font choice below was read off
`openfeast.org`'s own CSS (`view-source:https://openfeast.org/`), not
invented:

- Tokens: `bg` `#FFFFFF`, `surface` `#FAFAFA`, `ink` `#0A0A0A`, `ink2`
  `#4A4A4A`, `ink3` `#8A8A8A`, `hair` `#ECECEC`, `warm` `#BC9B77` (hue ~31
  degrees -- nowhere near the banned 155-205 teal/cyan band).
- Fraunces (serif display) + Inter (body) is the site's real type pairing.
  Neither font ships as a bundled `.ttf` with the site or the OSS repo, so
  this build substitutes `.serif` (New York) for display type and system SF
  for body text -- same shape language, not a pixel match. Swap in a real
  Fraunces file when the owner sources licensing for it.
- No left-edge border accents anywhere. Status and category are carried by
  full-perimeter capsule tags (`OFTag`), background tint, or a warm-tinted
  full-bordered card (`OFErrorBanner`), never a `border-left`.
- No em dashes in any UI copy, comments, or this document (double hyphens
  used throughout, matching the Rendus convention).

## Build

```bash
cd ios
xcodegen generate     # regenerates Openfeast.xcodeproj from project.yml
xcodebuild -project Openfeast.xcodeproj -scheme Openfeast \
  -destination 'generic/platform=iOS Simulator' build
```

Verified green on this machine: Xcode 26.2, xcodegen 2.44.1 (Homebrew),
`BUILD SUCCEEDED` for both targets (`Openfeast.app` and the embedded
`OpenfeastShare.appex`) from a from-scratch build (`DerivedData` wiped
first, rebuilt clean).

`project.yml` is the source of truth; `Openfeast.xcodeproj` is generated,
not hand-edited.

## Run on a simulator + screenshot

No signing team is configured (`DEVELOPMENT_TEAM: ""`, `CODE_SIGN_STYLE:
Automatic`) per the build brief -- the owner handles signing separately.
This runs on the Simulator only until a real Team ID is set.

```bash
xcrun simctl list devices available
xcrun simctl boot <UDID>
xcrun simctl install <UDID> \
  ~/Library/Developer/Xcode/DerivedData/Openfeast-*/Build/Products/Debug-iphonesimulator/Openfeast.app
xcrun simctl launch <UDID> com.openfeast.ios
xcrun simctl io <UDID> screenshot ios/screenshot.png
```

`ios/screenshot.png` was captured exactly this way against the
`WS10-iPhone-17` (iOS 26.2) simulator on 2026-08-21 and shows the Nearby
tab rendering **real, live data fetched from `https://openfeast.org/restaurants.json`
during the run** -- City Bistro, Panello, Osteria Giotto, and more, with
real scan counts. This is the one screen in this build proven end-to-end
against production, network call included.

Three additional screenshots from the same verification pass are also
checked in:

- `screenshot-feed.png` -- the Feed tab's honest empty state, from a real
  `GET /api/feed` call that returned zero posts.
- `screenshot-scan.png` -- the Scan tab's default state (no network call:
  the screen only calls out when a URL is entered or a share arrives).
- `screenshot-deeplink-search.png` -- proof the `openfeast://search?q=ramen`
  deep link correctly routes to the Search tab and prefills the query. This
  is also the screenshot that accidentally fired the one live `POST
  /api/search` call disclosed above; the error banner it shows is that
  call's real (broken) response, not fabricated.

### Why the routing hook uses a DEBUG launch environment variable

Same reasoning as Rendus: `OpenfeastApp.swift` reads
`ProcessInfo.processInfo.environment["OPENFEAST_DEBUG_DEEPLINK"]` and
`["OPENFEAST_DEBUG_TAB"]` on launch (DEBUG builds only) and drives
`AppRouter` directly -- the exact same code path `onOpenURL` and the tab
bar use. `xcrun simctl openurl` was avoided because it triggers a
Springboard "Open in Openfeast?" confirmation sheet for custom URL schemes,
which is OS chrome outside the app process and not reliably scriptable by
screen coordinate. Compiled out of Release builds.

```bash
xcrun simctl terminate <UDID> com.openfeast.ios   # must be a fresh launch: simctl launch on an already-running app just foregrounds it and skips @main, so env vars from a stale process won't apply
SIMCTL_CHILD_OPENFEAST_DEBUG_TAB="nearby|search|feed|scan" \
  xcrun simctl launch <UDID> com.openfeast.ios
```

## What the owner still has to do

1. **Team ID / signing.** `project.yml` sets `DEVELOPMENT_TEAM: ""` and
   `CODE_SIGN_STYLE: Automatic` per the build brief. Set a real team (team
   `798W86J2WQ` per the brief) in `project.yml` or Xcode, then re-run
   `xcodegen generate`, to run on a device or submit to TestFlight.
2. **App Store Connect app record.** None exists yet under
   `com.openfeast.ios`. Per the brief, the bundle id is already registered
   on the FY Network Apple account with App Groups, Associated Domains, NFC
   Tag Reading, and Siri capabilities available.
3. **Associated Domains / AASA.** `applinks:openfeast.org` is declared in
   `Openfeast/Openfeast.entitlements`, but confirmed 404 today at
   `https://openfeast.org/.well-known/apple-app-site-association`. Until
   the owner (or whoever owns the openfeast.org deploy) hosts that file
   with the real Team ID + bundle id, `https://openfeast.org/*` links open
   in Safari, not this app; `openfeast://` is the working internal-testing
   fallback.
4. **App Group activation.** `group.com.openfeast.ios` is a placeholder id
   in both targets' entitlements; per the brief it should already exist for
   team `798W86J2WQ`, but confirm the exact identifier matches once signing
   is wired up.
5. **App icon.** Not invented -- pulled directly from the live site's own
   `icon-512.png` (confirmed 200, real asset, referenced from
   `manifest.json`), upscaled to the required single-size 1024x1024 via
   `sips -z 1024 1024`, then flattened to strip the alpha channel
   (round-tripped through JPEG and back to PNG with `sips`) since App Store
   Connect validation prefers icons with no alpha at all -- same fix Rendus's
   README already documents needing. Confirmed `hasAlpha: no` before
   committing it.
6. **Backend bug independent of this app.** `GET /api/suggest` is down in
   production (Postgres auth failure, leaking the DB username in the error
   body). Not iOS's mandate to fix; flagged to the bottleneck board for the
   owning backend/infra shadow.
7. **The stubbed areas above** (photo/PDF menu scan, in-scan chat, dish AI
   preview image, feed photo posting, native bill split) are real product
   surfaces with real, documented API contracts already wired into
   `OpenfeastAPI` -- they need UI built on top, not new backend discovery.

## Project layout

```
ios/
  project.yml                    # XcodeGen source of truth
  Openfeast.xcodeproj/           # generated, do not hand-edit
  Openfeast/                     # app target
    OpenfeastApp.swift
    Info.plist, Openfeast.entitlements
    Models/                      # Restaurant, Dish, FeedPost, Menu, ChatMessage
    Networking/OpenfeastAPI.swift
    Storage/KeychainHelper.swift
    Design/Theme.swift           # color/font tokens from openfeast.org's CSS
    Design/Components.swift      # OFTag, OFDivider, OFEmptyState, OFErrorBanner, OFPrimaryButton
    Routing/AppRouter.swift      # deep links, tab state, share handoff
    Views/                       # RootTabView, NearbyView, SearchView, FeedView, ScanView
    AppIntents/OpenfeastIntents.swift
    Sample/SampleData.swift      # DEBUG-only preview fixtures, never hits prod
    Resources/Assets.xcassets    # AppIcon (real site icon, single-size 1024) + AccentColor
  OpenfeastShare/                # Share Extension target
    ShareViewController.swift
    Info.plist, OpenfeastShare.entitlements
  Shared/                        # compiled into BOTH targets
    AppGroupBridge.swift         # App Group handoff (Share Extension -> app)
  screenshot.png                 # Nearby tab, real production data
  screenshot-feed.png            # Feed tab, real empty state
  screenshot-scan.png            # Scan tab, default state
  screenshot-deeplink-search.png # deep-link routing proof (see disclosure above)
```
