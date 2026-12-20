# feature_android_emulator

A running Android Emulator shown and driven from your app: its screen as a stream of
frames, touches with several fingers at once, and Back, Home and Recent apps. Pure Dart,
without Flutter. `feature_android_emulator_components` has the view, its store and its
controller.

It talks to the emulator's own gRPC port, the one Android Studio's embedded emulator uses,
so it works with emulators started anywhere: by your app, by Android Studio or by hand. It
needs Linux, where each running emulator writes its port and token to
`$XDG_RUNTIME_DIR/avd/running/pid_<pid>.ini`; elsewhere it answers with
`UnsupportedPlatformFailure`. Files and the host go through `platform_io`, so it builds
for the web too.

```dart
final host = HostPlatformDatasource.forThisPlatform();
final files = FileSystemDatasource.forThisPlatform();
final EmulatorScreenRepository repository = EmulatorScreenRepositoryImpl(
  EmulatorConnectionDatasource(files, host),
  EmulatorControlDatasource(EmulatorScreensStore()),
  host,
);

final framesResult = await repository.watchScreen(
  'Pixel_6',
  largestWidth: 540,
  largestHeight: 1200,
);
```

| Method | Does |
| --- | --- |
| `watchScreen` | The screen as RGBA frames, sent when it changes (about 20 per second while animating) |
| `sendTouches` | Puts fingers down, moves or lifts them; each finger has its own id |
| `pressNavigationButton` | Back, Home or Recent apps |
| `closeScreen` | Closes the connection to that emulator |

- Devices are named as in `~/.android/avd` (`Pixel_6`), not as Android Studio shows them.
- `EmulatorScreensStore` keeps the open connections: make one per app and share it.
- Touches are placed as shares of the frame (0 to 1 across and down), whatever its size.
- Frames come upright even when an app turns itself to landscape: Android draws it sideways
  inside the upright screen. `frame.rotation` changes only when the device itself is turned
  (the emulator's rotate button). The components' Turn the screen button handles both.
- The messages are encoded by hand for the few fields used, so no `protoc` is needed.
