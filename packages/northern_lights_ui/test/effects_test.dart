// The light of every part, turned down in each of the three places: for the app,
// for one kind of part and for one part. The nearest place wins.
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core/ui_core.dart';

void _none() {}
void _any(Object? value) {}

final _shot = GlobalKey();
final _first = DateTime(2020), _last = DateTime(2032);
final _day = DateTime(2026, 6, 18);
final _plain = AuroraEffects.plain.asStyle();
final _full = AuroraEffects.full.asStyle();

const _places = [
  AuroraDestination(icon: AuroraIcon(AuroraIcons.home), label: 'Today'),
  AuroraDestination(icon: AuroraIcon(AuroraIcons.folder), label: 'Projects'),
  AuroraDestination(icon: AuroraIcon(AuroraIcons.chart), label: 'Reports'),
];

typedef _Part = (
  Widget Function(AuroraStyle? style) part,
  AuroraThemeData Function(AuroraThemeData theme, AuroraStyle style) kind,
);

final Map<String, _Part> _parts = {
  'slide to confirm': (
    (style) => AuroraSlideToConfirm(
      style: style,
      label: 'Slide to pay',
      onConfirm: _none,
    ),
    (theme, style) => theme.copyWith(confirmStyle: style),
  ),
  'button group': (
    (style) => AuroraButtonGroup(
      style: style,
      semanticLabel: 'Zoom',
      items: const [
        AuroraButtonGroupItem(label: 'Smaller', onPressed: _none),
        AuroraButtonGroupItem(label: 'In between', onPressed: _none),
        AuroraButtonGroupItem(label: 'Larger', onPressed: _none),
      ],
    ),
    (theme, style) => theme.copyWith(buttonStyle: style),
  ),
  'toggle group': (
    (style) => AuroraToggleGroup<int>(
      style: style,
      semanticLabel: 'View',
      options: const [
        AuroraSegment(value: 1, label: 'List'),
        AuroraSegment(value: 2, label: 'Board'),
      ],
      selected: const {1},
      onSelectionChanged: _any,
    ),
    (theme, style) => theme.copyWith(toggleGroupStyle: style),
  ),
  'split button': (
    (style) => AuroraSplitButton.primary(
      style: style,
      label: 'Send',
      onPressed: _none,
      actions: const [AuroraSplitAction(label: 'Later', onPressed: _none)],
    ),
    (theme, style) => theme.copyWith(buttonStyle: style),
  ),
  'floating button': (
    (style) => AuroraFloatingActionButton(
      style: style,
      icon: const AuroraIcon(AuroraIcons.add),
      semanticLabel: 'New task',
      onPressed: _none,
    ),
    (theme, style) => theme.copyWith(floatingActionButtonStyle: style),
  ),
  'pagination': (
    (style) =>
        AuroraPagination(style: style, page: 2, pageCount: 3, onChanged: _any),
    (theme, style) => theme.copyWith(paginationStyle: style),
  ),
  'page dots': (
    (style) => AuroraPageDots(
      style: style,
      pageCount: 3,
      page: 1,
      onPageChanged: _any,
    ),
    (theme, style) => theme.copyWith(pageDotsStyle: style),
  ),
  'steps': (
    (style) => AuroraStepProgress(
      style: style,
      steps: const ['Account', 'Workspace', 'People'],
      currentStep: 1,
    ),
    (theme, style) => theme.copyWith(stepProgressStyle: style),
  ),
  'tabs': (
    (style) => AuroraTabBar(
      style: style,
      tabs: const [
        AuroraTab(label: 'Overview'),
        AuroraTab(label: 'Hours'),
      ],
      selectedIndex: 0,
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(tabStyle: style),
  ),
  'navigation bar': (
    (style) => AuroraNavigationBar(
      style: style,
      destinations: _places,
      selectedIndex: 1,
      onDestinationSelected: _any,
    ),
    (theme, style) => theme.copyWith(navigationStyle: style),
  ),
  'sidebar': (
    (style) => SizedBox(
      height: 300,
      child: AuroraNavigationRail(
        style: style,
        extended: true,
        destinations: _places,
        selectedIndex: 1,
        onDestinationSelected: _any,
      ),
    ),
    (theme, style) => theme.copyWith(navigationStyle: style),
  ),
  'checkbox group': (
    (style) => AuroraCheckboxGroup<int>(
      style: style,
      labelText: 'Days',
      options: const [1, 2],
      labelOf: (day) => 'Day $day',
      value: const {1},
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(checkboxStyle: style),
  ),
  'search field': (
    (style) => AuroraSearchField(style: style, hintText: 'Search'),
    (theme, style) => theme.copyWith(textFieldStyle: style),
  ),
  'password field': (
    (style) => AuroraPasswordField(style: style, semanticLabel: 'Password'),
    (theme, style) => theme.copyWith(textFieldStyle: style),
  ),
  'number field': (
    (style) => AuroraNumberField(
      style: style,
      semanticLabel: 'Copies',
      value: 3,
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(textFieldStyle: style),
  ),
  'one-time code': (
    (style) =>
        AuroraOtpField(style: style, semanticLabel: 'Code', autofocus: true),
    (theme, style) => theme.copyWith(textFieldStyle: style),
  ),
  'combobox': (
    (style) => AuroraCombobox<String>(
      style: style,
      labelText: 'City',
      options: const ['Beirut', 'Berlin'],
      displayStringForOption: (city) => city,
      onSelected: _any,
    ),
    (theme, style) => theme.copyWith(textFieldStyle: style),
  ),
  'tag input': (
    (style) => AuroraTagInput<String>(
      style: style,
      labelText: 'Labels',
      values: const [],
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(textFieldStyle: style),
  ),
  'file upload': (
    (style) => AuroraFileUpload(
      style: style,
      dragging: true,
      labelText: 'Receipts',
      buttonLabel: 'Choose files',
      onPressed: _none,
    ),
    (theme, style) => theme.copyWith(fileUploadStyle: style),
  ),
  'rating': (
    (style) => AuroraRating(style: style, value: 3, onChanged: _any),
    (theme, style) => theme.copyWith(ratingStyle: style),
  ),
  'range slider': (
    (style) => AuroraRangeSlider(
      style: style,
      values: const RawRangeValues(0.2, 0.7),
      startLabel: 'From',
      endLabel: 'To',
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(sliderStyle: style),
  ),
  'calendar': (
    (style) => AuroraCalendar(
      style: style,
      firstDate: _first,
      lastDate: _last,
      currentDate: _day,
      selectedDate: _day,
      onDateChanged: _any,
    ),
    (theme, style) => theme.copyWith(calendarStyle: style),
  ),
  'date picker': (
    (style) => AuroraDatePicker(
      style: style,
      value: _day,
      firstDate: _first,
      lastDate: _last,
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(selectStyle: style),
  ),
  'time field': (
    (style) => AuroraTimeField(
      style: style,
      semanticLabel: 'Starts at',
      value: const AuroraTimeOfDay(hour: 9, minute: 15),
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(textFieldStyle: style),
  ),
  'ruler': (
    (style) => AuroraRulerPicker(
      style: style,
      value: 64,
      semanticLabel: 'Weight',
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(pickerStyle: style),
  ),
  'dial': (
    (style) => AuroraDialPicker(
      style: style,
      value: 21,
      max: 40,
      semanticLabel: 'Warmth',
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(pickerStyle: style),
  ),
  'wheels': (
    (style) => AuroraWheelPicker(
      style: style,
      semanticLabel: 'Remind me at',
      columns: [
        AuroraWheelColumn(itemCount: 24, itemLabel: (index) => '$index'),
      ],
      selection: const [8],
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(pickerStyle: style),
  ),
  'icon button': (
    (style) => AuroraIconButton(
      style: style,
      icon: const AuroraIcon(AuroraIcons.home),
      semanticLabel: 'Home',
      isSelected: true,
      onPressed: _none,
    ),
    (theme, style) => theme.copyWith(iconButtonStyle: style),
  ),
  'radio': (
    (style) => AuroraRadio<int>(
      style: style,
      value: 1,
      groupValue: 1,
      onChanged: _any,
      label: const Text('Mornings'),
    ),
    (theme, style) => theme.copyWith(radioStyle: style),
  ),
  'segmented button': (
    (style) => AuroraSegmentedButton<int>(
      style: style,
      segments: const [
        AuroraSegment(value: 1, label: 'List'),
        AuroraSegment(value: 2, label: 'Board'),
      ],
      value: 1,
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(segmentedStyle: style),
  ),
  'chip': (
    (style) => AuroraChip(
      style: style,
      label: const Text('Open'),
      selected: true,
      onSelected: _any,
    ),
    (theme, style) => theme.copyWith(chipStyle: style),
  ),
  'list row': (
    (style) => AuroraListTile(
      style: style,
      title: const Text('Every week'),
      selected: true,
      onTap: _none,
    ),
    (theme, style) => theme.copyWith(listTileStyle: style),
  ),
  'progress bar': (
    (style) => AuroraProgressBar(style: style, value: 0.7),
    (theme, style) => theme.copyWith(progressStyle: style),
  ),
  'spinner': (
    (style) => AuroraSpinner(style: style),
    (theme, style) => theme.copyWith(progressStyle: style),
  ),
  'avatar': (
    (style) => AuroraAvatar(style: style, initials: 'MR', active: true),
    (theme, style) => theme.copyWith(avatarStyle: style),
  ),
  'badge': (
    (style) => AuroraBadge(style: style, label: '4', active: true),
    (theme, style) => theme.copyWith(badgeStyle: style),
  ),
  'tag': (
    (style) =>
        AuroraTag(style: style, label: const Text('Running'), active: true),
    (theme, style) => theme.copyWith(tagStyle: style),
  ),
  'timeline': (
    (style) => AuroraTimeline(
      style: style,
      entries: const [
        AuroraTimelineEntry(title: Text('Packed')),
        AuroraTimelineEntry(
          title: Text('On its way'),
          status: AuroraTimelineStatus.current,
        ),
      ],
    ),
    (theme, style) => theme.copyWith(timelineStyle: style),
  ),
  'chat bubble': (
    (style) => AuroraChatBubble(
      style: style,
      side: AuroraChatSide.outgoing,
      text: 'All six of them.',
      time: _day,
      status: AuroraChatStatus.sending,
    ),
    (theme, style) => theme.copyWith(chatBubbleStyle: style),
  ),
  'carousel': (
    (style) => AuroraCarousel(
      style: style,
      itemCount: 3,
      height: 80,
      itemBuilder: (context, index) => const SizedBox.expand(),
    ),
    (theme, style) => theme.copyWith(carouselStyle: style),
  ),
  'meter': (
    (style) => AuroraMeter(style: style, value: 0.7, semanticLabel: 'Storage'),
    (theme, style) => theme.copyWith(meterStyle: style),
  ),
  'sound bars': (
    (style) => AuroraSoundBars.recording(0.7, style: style),
    (theme, style) => theme.copyWith(soundBarsStyle: style),
  ),
  'work mark': (
    (style) => AuroraWorkMark(style: style, state: RawWorkState.working),
    (theme, style) => theme.copyWith(workMarkStyle: style),
  ),
};

/// The most colour of any point, with the pointer over the part and the main
/// button held down.
Future<int> _colour(
  WidgetTester tester,
  Widget part, {
  AuroraEffects app = AuroraEffects.full,
  AuroraThemeData Function(AuroraThemeData theme)? kind,
}) async {
  final theme = AuroraThemeData.dark(effects: app);
  await tester.pumpWidget(
    AuroraApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      theme: kind == null ? theme : kind(theme),
      home: Center(
        child: RepaintBoundary(
          key: _shot,
          child: SizedBox(
            width: 380,
            child: Center(heightFactor: 1, child: part),
          ),
        ),
      ),
    ),
  );
  await _still(tester);
  final mouse = await tester.startGesture(
    tester.getCenter(find.byKey(_shot)),
    kind: PointerDeviceKind.mouse,
  );
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 200));
  final box =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final data = (await tester.runAsync(() async {
    final image = await box.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes!;
  }))!;
  await mouse.cancel();
  await _still(tester);
  var most = 0;
  for (var i = 0; i < data.lengthInBytes; i += 4) {
    final p = [for (var k = 0; k < 3; k++) data.getUint8(i + k)]..sort();
    if (p[2] - p[0] > most) most = p[2] - p[0];
  }
  return most;
}

// A piece that works moves on, so this waits for the rest only.
Future<void> _still(WidgetTester tester) async {
  await tester.pump();
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  setUpAll(auroraLoadFonts);
  setUp(() async {
    await TestWidgetsFlutterBinding.instance.runAsync(AuroraProgram.load);
  });

  for (final MapEntry(key: name, value: (part, kind)) in _parts.entries) {
    testWidgets('the light of the $name is turned down in three places', (
      tester,
    ) async {
      expect(await _colour(tester, part(null)), greaterThan(20));
      expect(
        await _colour(tester, part(null), app: AuroraEffects.plain),
        0,
        reason: 'none in the app',
      );
      expect(
        await _colour(tester, part(null), kind: (theme) => kind(theme, _plain)),
        0,
        reason: 'none for its kind',
      );
      expect(
        await _colour(tester, part(_plain)),
        0,
        reason: 'none for the part',
      );
      expect(
        await _colour(
          tester,
          part(null),
          app: AuroraEffects.plain,
          kind: (theme) => kind(theme, _full),
        ),
        greaterThan(20),
        reason: 'its kind over the app',
      );
      expect(
        await _colour(
          tester,
          part(_full),
          app: AuroraEffects.plain,
          kind: (theme) => kind(theme, _plain),
        ),
        greaterThan(20),
        reason: 'the part over its kind',
      );
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
