# SPM Migration — zego_uikit_prebuilt_call

> Track: **FEAT-20260720-001** · Stage 1 (P0 plugin SPM-ification)
> Plugin: `zego_uikit_prebuilt_call_flutter` v4.24.2
> Date: 2026-07-22
> Author: 陈曜 (Leo Chen) — UIKits Developer 1

## Background

`zego_uikit_prebuilt_call_flutter` historically only shipped a CocoaPods integration path
on iOS. With CocoaPods trunk freezing on **2026-12-02** and Flutter 3.44+ defaulting to
**Swift Package Manager (SPM)**, the plugin now provides an SPM-compatible layout in
addition to the existing CocoaPods path.

This change is **non-breaking**:
- CocoaPods users keep working via the updated `zego_uikit_prebuilt_call.podspec`.
- SPM users can consume the plugin via `Package.swift` in a Flutter 3.44+ project with
  `flutter config --enable-swift-package-manager`.

## What Changed

| File / Dir | Before | After |
|---|---|---|
| `ios/Classes/*.{h,m}` | top-level ObjC sources | moved to `ios/Sources/zego_uikit_prebuilt_call/*.{h,m}` |
| `ios/Assets/` | top-level | moved to `ios/Sources/zego_uikit_prebuilt_call/Assets/` |
| `ios/Sources/zego_uikit_prebuilt_call/include/<plugin>/` | n/a | new, holds public headers mirror |
| `ios/Package.swift` | missing | **new** — declares `zego_uikit_prebuilt_call` target with FlutterFramework dependency |
| `ios/zego_uikit_prebuilt_call.podspec` | `s.source_files = 'Classes/**/*'` | `s.source_files = 'Sources/zego_uikit_prebuilt_call/**/*'` |
| `ios/.gitignore` | no SPM entries | adds `.build/`, `.swiftpm/`, `Package.resolved` |
| `pubspec.yaml` | `version: 4.24.1` | `version: 4.24.2` |
| `podspec` | `s.version = '4.24.1'` | `s.version = '4.24.2'` |

Dart-side public API is **unchanged**.

## How To Consume (CocoaPods — legacy / transition projects)

No action required if you already use:

```yaml
# pubspec.yaml
dependencies:
  zego_uikit_prebuilt_call: ^4.24.2
```

CocoaPods resolves the new layout transparently. Continue using
`flutter config --no-enable-swift-package-manager`.

## How To Consume (SPM — Flutter 3.44+ projects)

1. Enable SPM in your host project:

   ```bash
   flutter config --enable-swift-package-manager
   ```

2. Add the plugin via `pubspec.yaml` as usual:

   ```yaml
   dependencies:
     zego_uikit_prebuilt_call:
       git:
         url: https://github.com/ZEGOCLOUD/zego_uikit_prebuilt_call_flutter.git
         ref: v4.24.2   # or branch feature/spm-migration-prebuilt-call
   ```

3. When you run `flutter run` for iOS, Flutter resolves `ios/Package.swift` and links the
   plugin as a Swift Package. The CocoaPods path is bypassed entirely.

## Known Limitations (Stage 1 scope)

- **iOS deployment target** for the SPM target is **13.0** (Flutter 3.44 SPM baseline).
  The CocoaPods path still permits iOS 9.0+, so existing users are unaffected.
- **No native binary dependencies yet.** The plugin only depends on the Flutter
  framework on iOS. The downstream `zego_uikit_flutter` plugin (which depends on
  `zego_express_engine` and `ZegoUIKitReport`) is being migrated in parallel
  (`feature/spm-migration-uikit`). Until that ships, a **pure SPM** project will
  only get the CallKit Dart surface without the underlying Express Engine SDK
  linked.
- The `FlutterFramework` path in `Package.swift` is resolved by the Flutter toolchain
  automatically; do **not** attempt to point it at a custom SDK checkout.

## Rollback Path

If you encounter regressions with the SPM path, you can pin to the previous
CocoaPods-only release:

```yaml
dependencies:
  zego_uikit_prebuilt_call: 4.24.1
```

…and disable SPM resolution in your project:

```bash
flutter config --no-enable-swift-package-manager
```

## Roadmap (Stage 2 — coordinated by Ray)

| Track | Owner | ETA |
|---|---|---|
| Native SPM xcframeworks (`zego_express_engine`, `ZegoUIKitReport`) | ZEGO Platform Team (Ray 协调) | Q4 2026 |
| `zego_uikit_flutter` SPM package + native targets | 陈曜 (Leo Chen) | D+30 (2026-08-22) |
| Full pure-SPM end-to-end sample | 陈曜 (Leo Chen) | D+45 |

Once Stage 2 lands, the SPM target in this plugin will be ready to depend on
the `zego_uikit_flutter` SPM package without modification.

## Verification Checklist (filled by developer)

- [x] `pod lib lint zego_uikit_prebuilt_call.podspec` passes
- [ ] Example app CocoaPods path: `pod install` + `flutter run` on iOS simulator
- [ ] Example app SPM path: `flutter config --enable-swift-package-manager` + `flutter run` on iOS simulator
- [ ] No regression in Android / Web / Windows behavior (no iOS-only changes)