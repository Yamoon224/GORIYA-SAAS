# Goriya SaaS — build macOS

Wrapper Flutter desktop qui charge `https://entreprise.goriya.net/auth/signin` dans une WebView
(`flutter_inappwebview`, WKWebView côté macOS / WebView2 côté Windows).

## Prérequis (Mac)

| Outil | Version | Installation |
|-------|---------|--------------|
| macOS | 12 Monterey ou + | — |
| Xcode | 15 ou + | App Store, puis `sudo xcodebuild -runFirstLaunch` |
| CocoaPods | 1.13 ou + | `sudo gem install cocoapods` (ou `brew install cocoapods`) |
| Flutter | 3.44 (canal stable) | `git clone https://github.com/flutter/flutter.git -b stable` |

```bash
flutter doctor            # tout doit être vert pour "macOS toolchain"
flutter config --enable-macos-desktop
```

## Compilation

```bash
cd saas
flutter pub get
flutter run -d macos                 # build debug + lancement
flutter build macos --release        # bundle: build/macos/Build/Products/Release/Goriya SaaS.app
```

Le `Podfile` de `macos/` est généré automatiquement au premier build.

## Ce qui est déjà configuré dans le repo

- `macos/` : projet Xcode complet (`flutter create --platforms=macos`).
- `macos/Runner/Configs/AppInfo.xcconfig`
  - `PRODUCT_NAME = Goriya SaaS`
  - `PRODUCT_BUNDLE_IDENTIFIER = com.goriya.entrepriseDesktop`
- Entitlements (`Release.entitlements` + `DebugProfile.entitlements`) :
  `com.apple.security.network.client` ajouté — sans lui la WebView n'a pas d'accès réseau
  sous le sandbox macOS.

## Signature / distribution

1. Ouvrir `macos/Runner.xcworkspace` dans Xcode.
2. Cible **Runner** → onglet **Signing & Capabilities** → choisir la Team Apple Developer.
3. Distribution hors App Store (notarisation) :
   ```bash
   flutter build macos --release
   xcrun notarytool submit "build/macos/Build/Products/Release/Goriya SaaS.app" \
     --apple-id <id> --team-id <team> --password <app-specific-pwd> --wait
   xcrun stapler staple "build/macos/Build/Products/Release/Goriya SaaS.app"
   ```
4. Pour un `.dmg` : `brew install create-dmg` puis `create-dmg "Goriya SaaS.app"`.

## Changer l'URL cible

`lib/main.dart` → constante `kAppUrl`.
