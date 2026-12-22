# Trust — UI Recreation Shell (LARP build)

An unofficial SwiftUI recreation of the Trust Wallet iOS interface (v26.47.17 look & feel).
**This is a UI shell only.** It does not create a wallet, seed phrase, private keys, or any real
cryptocurrency transaction. Every balance, address, price, NFT, dApp connection and transaction
is fake mock data stored locally in `UserDefaults`.

## What works (all simulated)

- **Home** — portfolio list, total balance, hide balances, promo carousel, Crypto / NFTs tabs, search
- **Asset detail** — mock price chart with timeframes, balance card, About, Buy / Sell / Send / Receive actions
- **Buy** — pick currency + coin, enter an amount on the custom keypad (or presets), choose payment method;
  **Continue credits that coin's mock holding** and logs a mock transaction, then shows a Lottie success screen
- **Sell** — sell mock holdings for mock fiat via a payout method
- **Swap** — swap between two assets at fixed mock rates
- **Send** — recipient address / contacts / scanner mock, amount validation, confirm, mock fee, success
- **Receive** — deterministic fake address per coin + generated QR code, copy / share, network filter
- **History** — filterable mock transactions with detail sheet
- **Discover** — mock dApp directory with a simulated "Connect dApp" sheet
- **Settings** — currency picker, language, theme (system / light / dark), hide balances, wallets manager,
  address book (add/remove contacts), Face ID / passcode / auto-lock / security scanner toggles,
  notification toggles, clear browser cache, reset demo data
- **Notifications** sheet, **NFT** detail sheet, **QR scanner** mock

## Assets

- Inter fonts, Lottie animations (`SuccessAnimation`, `LoaderSpin`, `EmptyWallet`, …), app icon and
  brand logo come from the iOS bundle.
- Coin / token logos are fetched from the public `trustwallet/assets` repository (two lettered fallbacks).
- Coin data lives in `Trust/Resources/coins_seed.json` (54 assets, initial demo total ≈ $1,228.20).

## Build (GitHub Actions)

The project is generated with [XcodeGen](https://github.com/yonaskolb/XcodeGen) on CI and built
unsigned for `iphoneos`.

- Workflow: `.github/workflows/build.yml` (macos-15, `brew install xcodegen`, `xcodegen generate`,
  `xcodebuild`, packages `Payload/Trust.app` into `Trust-larp-unsigned.ipa`, uploads artifact)
- Dependency: [`airbnb/lottie-spm`](https://github.com/airbnb/lottie-spm) (precompiled XCFramework)
- Run manually: `gh workflow run build.yml`
- Download artifact: `gh run download -n Trust-larp-unsigned-ipa`

## Local generation (macOS with XcodeGen)

```sh
brew install xcodegen
xcodegen generate
open Trust.xcodeproj
```

Bundle id: `com.sixdays.trust.larp` · Display name: `Trust` · Minimum iOS: 17.0 · iPhone only.
