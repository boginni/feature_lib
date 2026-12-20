# feature_android_emulator_components

A running Android Emulator inside a Flutter page: its live screen, touched with the mouse
or a touchscreen, fingers you place and keep pressed or bind to keys, plus Turn the screen,
Back, Home and Recent apps. Built over `feature_android_emulator`; no l10n and no router, so texts come in an
`EmulatorScreenTextsEntity` and the page and its route are yours.

```dart
final store = EmulatorScreenStore();
final controller = EmulatorScreenController(
  repository,
  store: store,
  deviceName: 'Pixel_6',
  fingersController: EmulatorFingersController(
    repository,
    store: store,
    deviceName: 'Pixel_6',
  ),
);

Scaffold(
  appBar: AppBar(
    actions: [EmulatorScreenActionsView(controller: controller, texts: texts)],
  ),
  body: EmulatorScreenView(controller: controller, texts: texts),
);
```

**Fingers** (shown in a hint bar under the screen, `howToUseFingers`):

| Do | Gets |
| --- | --- |
| Click or drag | The mouse is a finger while pressed |
| Ctrl+click | A finger stays pressed there (a dot); Ctrl+click the dot to lift it |
| Shift+click, then a key | That key presses there while held (a dot with the key's name); Shift+click the dot to remove it |
| Esc | Lifts every held finger; cancels a Shift+click waiting for a key |

All of them are down at once, so a held finger, several keys and the mouse make a multi-touch
gesture. Keys bound to fingers aren't saved yet: they last while the view is open.

- `EmulatorScreenView` starts the screen after its first frame and closes it when disposed.
- The screen is asked for at most 540×1200 (`largestFrameWidth`, `largestFrameHeight` on the
  controller), about 2.6 MB a frame. Frames that arrive while one is being decoded wait, and
  only the latest is shown.
- An app that turns itself to landscape is drawn sideways inside the upright frame: Turn the
  screen turns the picture and the touches with it (`clockwiseQuarterTurns` in the store).
- A missing device name is an `EmulatorNotGivenFailure`, an emulator that is off or gets
  closed an `EmulatorNotRunningFailure`, each with its own text and Try again.
