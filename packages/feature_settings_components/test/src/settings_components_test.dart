import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(1200, 800),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
  }

  testWidgets('given each kind of row when used '
      'then it calls back with the new value', (tester) async {
    final changes = <Object?>[];
    final textController = TextEditingController();
    addTearDown(textController.dispose);

    await pump(
      tester,
      SettingsGroupComponent(
        title: 'Audio',
        hint: 'How it sounds',
        children: [
          SwitchSettingTile(title: 'On', value: false, onChanged: changes.add),
          ChoiceSettingTile<int>(
            title: 'Beats',
            value: 3,
            options: const [
              SettingOptionEntity(value: 3, label: 'Three'),
              SettingOptionEntity(value: 4, label: 'Four'),
            ],
            onChanged: changes.add,
          ),
          ChoiceSettingTile<String?>(
            title: 'Language',
            value: 'pt',
            style: ChoiceStyleEnum.menu,
            options: const [
              SettingOptionEntity(value: null, label: 'System'),
              SettingOptionEntity(value: 'pt', label: 'Português'),
            ],
            onChanged: changes.add,
          ),
          OptionListSettingTile<String>(
            value: 'wood',
            options: const [
              SettingOptionEntity(value: 'wood', label: 'Wood'),
              SettingOptionEntity(value: 'bell', label: 'Bell'),
            ],
            onChanged: changes.add,
            trailingOf: (option) => IconButton(
              onPressed: () => changes.add('hear ${option.value}'),
              icon: const Icon(Icons.play_arrow),
            ),
          ),
          TextSettingTile(
            title: 'Name',
            textController: textController,
            onChanged: changes.add,
          ),
        ],
      ),
    );

    await tester.tap(find.byType(Switch));
    await tester.tap(find.text('Four'));
    await tester.tap(find.text('Português'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('System').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.play_arrow).last);
    await tester.tap(find.text('Bell'));
    await tester.enterText(find.byType(TextField), 'Bru');

    expect(changes, [true, 4, null, 'hear bell', 'bell', 'Bru']);
  });

  testWidgets('given a slider when dragged '
      'then it calls back on the way and at the end', (tester) async {
    var value = 0.2;
    double? last;
    await pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => SliderSettingTile(
          title: 'Volume',
          value: value,
          min: 0,
          max: 1,
          valueLabel: '${(value * 100).round()}%',
          onChanged: (changed) => setState(() => value = changed),
          onChangeEnd: (changed) => last = changed,
        ),
      ),
    );

    await tester.drag(find.byType(Slider), const Offset(1000, 0));
    await tester.pump();

    expect(find.text('100%'), findsOneWidget);
    expect(last, 1);
  });

  testWidgets('given no callback when a row is tapped '
      'then it is disabled and shows its error', (tester) async {
    await pump(
      tester,
      const SwitchSettingTile(
        title: 'Microphone',
        value: false,
        onChanged: null,
        error: 'Not found',
      ),
    );

    await tester.tap(find.text('Microphone'));

    expect(find.text('Not found'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNull);
  });

  group('SettingsAdaptiveLayout', () {
    Widget layout() {
      String? selected;

      return StatefulBuilder(
        builder: (context, setState) => SettingsAdaptiveLayout(
          selectedId: selected,
          onSelect: (id) => setState(() => selected = id),
          sections: const [
            SettingsSectionEntity(
              id: 'a',
              title: 'First',
              children: [SizedBox(height: 3000, child: Text('in a'))],
            ),
            SettingsSectionEntity(
              id: 'b',
              title: 'Second',
              children: [SizedBox(height: 3000, child: Text('in b'))],
            ),
          ],
        ),
      );
    }

    double offset(WidgetTester tester) => tester
        .state<ScrollableState>(find.byType(Scrollable).last)
        .position
        .pixels;

    testWidgets('given a wide page when switching sections '
        'then each keeps its own scroll position', (tester) async {
      await pump(tester, layout());
      expect(find.text('in b'), findsNothing);

      await tester.drag(find.byType(Scrollable).last, const Offset(0, -900));
      await tester.pumpAndSettle();
      final left = offset(tester);
      expect(left, greaterThan(0));

      await tester.tap(find.text('Second'));
      await tester.pumpAndSettle();
      expect(offset(tester), 0);

      await tester.tap(find.text('First').first);
      await tester.pumpAndSettle();
      expect(offset(tester), left);
    });

    testWidgets('given a narrow page when shown '
        'then the sections are in one list', (tester) async {
      await pump(tester, layout(), size: const Size(400, 800));

      expect(find.byType(SettingsSplitLayout), findsNothing);
      expect(find.text('in a'), findsOneWidget);
    });
  });

  testWidgets('given the dialog when closed then it says so', (tester) async {
    var isClosed = false;
    await pump(
      tester,
      SettingsDialogLayout(
        title: 'Settings',
        closeLabel: 'Close',
        onClose: () => isClosed = true,
        child: const Text('content'),
      ),
    );

    await tester.tap(find.byTooltip('Close'));

    expect(isClosed, isTrue);
    expect(find.text('content'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
