// The light of every part, turned down in each of the three places: for the app,
// for one kind of part and for one part. The nearest place wins.
import 'dart:ui' as ui;

import 'package:backlit_ui/backlit_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// How much colour walls, panels and inks have by themselves.
final _isGrey = lessThan(12);

void _none() {}
void _any(Object? value) {}

final _shot = GlobalKey();
final _first = DateTime(2020), _last = DateTime(2032);
final _day = DateTime(2026, 6, 18);
final _plain = BacklitEffects.plain.asStyle();
final _full = BacklitEffects.full.asStyle();

const _places = [
  BacklitDestination(icon: BacklitIcon(BacklitIcons.home), label: 'Today'),
  BacklitDestination(icon: BacklitIcon(BacklitIcons.folder), label: 'Projects'),
  BacklitDestination(icon: BacklitIcon(BacklitIcons.chart), label: 'Reports'),
];

typedef _Part = (
  Widget Function(BacklitStyle? style) part,
  BacklitThemeData Function(BacklitThemeData theme, BacklitStyle style) kind,
);

final Map<String, _Part> _parts = {
  'button group': (
    (style) => BacklitButtonGroup(
      style: style,
      semanticLabel: 'Zoom',
      items: const [
        BacklitButtonGroupItem(label: 'Smaller', onPressed: _none),
        BacklitButtonGroupItem(label: 'In between', onPressed: _none),
        BacklitButtonGroupItem(label: 'Larger', onPressed: _none),
      ],
    ),
    (theme, style) => theme.copyWith(buttonStyle: style),
  ),
  'toggle group': (
    (style) => BacklitToggleGroup<int>(
      style: style,
      semanticLabel: 'View',
      options: const [
        BacklitSegment(value: 1, label: 'List'),
        BacklitSegment(value: 2, label: 'Board'),
      ],
      selected: const {1},
      onSelectionChanged: _any,
    ),
    (theme, style) => theme.copyWith(toggleStyle: style),
  ),
  'split button': (
    (style) => BacklitSplitButton.primary(
      style: style,
      label: 'Send',
      onPressed: _none,
      actions: const [BacklitSplitAction(label: 'Later', onPressed: _none)],
    ),
    (theme, style) => theme.copyWith(buttonStyle: style),
  ),
  'floating button': (
    (style) => BacklitFloatingActionButton(
      style: style,
      icon: const BacklitIcon(BacklitIcons.add),
      semanticLabel: 'New task',
      onPressed: _none,
    ),
    (theme, style) => theme.copyWith(floatingActionButtonStyle: style),
  ),
  'pagination': (
    (style) =>
        BacklitPagination(style: style, page: 2, count: 3, onChanged: _any),
    (theme, style) => theme.copyWith(paginationStyle: style),
  ),
  'page dots': (
    (style) => BacklitPageDots(
      style: style,
      pageCount: 3,
      page: 1,
      onPageChanged: _any,
    ),
    (theme, style) => theme.copyWith(pageDotsStyle: style),
  ),
  'steps': (
    (style) => BacklitStepProgress(
      style: style,
      steps: const ['Account', 'Workspace', 'People'],
      current: 1,
    ),
    (theme, style) => theme.copyWith(stepStyle: style),
  ),
  'tabs': (
    (style) => BacklitTabBar(
      style: style,
      tabs: const [
        BacklitTab(label: 'Overview'),
        BacklitTab(label: 'Hours'),
      ],
      selectedIndex: 0,
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(tabStyle: style),
  ),
  'navigation bar': (
    (style) => BacklitNavigationBar(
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
      child: BacklitNavigationRail(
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
    (style) => BacklitCheckboxGroup<int>(
      style: style,
      legendText: 'Days',
      options: const [1, 2],
      labelOf: (day) => 'Day $day',
      value: const {1},
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(checkboxStyle: style),
  ),
  'search field': (
    (style) => BacklitSearchField(style: style, hintText: 'Search'),
    (theme, style) => theme.copyWith(textFieldStyle: style),
  ),
  'password field': (
    (style) => BacklitPasswordField(style: style, semanticLabel: 'Password'),
    (theme, style) => theme.copyWith(textFieldStyle: style),
  ),
  'number field': (
    (style) => BacklitNumberField(
      style: style,
      semanticLabel: 'Copies',
      value: 3,
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(textFieldStyle: style),
  ),
  'one-time code': (
    (style) =>
        BacklitOtpField(style: style, semanticLabel: 'Code', autofocus: true),
    (theme, style) => theme.copyWith(textFieldStyle: style),
  ),
  'combobox': (
    (style) => BacklitCombobox<String>(
      style: style,
      labelText: 'City',
      options: const ['Beirut', 'Berlin'],
      displayStringForOption: (city) => city,
      onSelected: _any,
    ),
    (theme, style) => theme.copyWith(textFieldStyle: style),
  ),
  'tag input': (
    (style) => BacklitTagInput<String>(
      style: style,
      labelText: 'Labels',
      values: const [],
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(textFieldStyle: style),
  ),
  'file upload': (
    (style) => BacklitFileUpload(
      style: style,
      dragging: true,
      labelText: 'Receipts',
      buttonLabel: 'Choose files',
      onPressed: _none,
    ),
    (theme, style) => theme.copyWith(fileUploadStyle: style),
  ),
  'rating': (
    (style) => BacklitRating(style: style, value: 3, onChanged: _any),
    (theme, style) => theme.copyWith(ratingStyle: style),
  ),
  'range slider': (
    (style) => BacklitRangeSlider(
      style: style,
      values: const RawRangeValues(0.2, 0.7),
      startLabel: 'From',
      endLabel: 'To',
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(sliderStyle: style),
  ),
  'calendar': (
    (style) => BacklitCalendar(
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
    (style) => BacklitDatePicker(
      style: style,
      value: _day,
      firstDate: _first,
      lastDate: _last,
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(selectStyle: style),
  ),
  'time field': (
    (style) => BacklitTimeField(
      style: style,
      semanticLabel: 'Starts at',
      value: const BacklitTimeOfDay(hour: 9, minute: 15),
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(textFieldStyle: style),
  ),
  'ruler': (
    (style) => BacklitRulerPicker(
      style: style,
      value: 64,
      semanticLabel: 'Weight',
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(pickerStyle: style),
  ),
  'dial': (
    (style) => BacklitDialPicker(
      style: style,
      value: 21,
      max: 40,
      semanticLabel: 'Warmth',
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(pickerStyle: style),
  ),
  'wheels': (
    (style) => BacklitWheelPicker(
      style: style,
      semanticLabel: 'Remind me at',
      columns: [
        BacklitWheelColumn(itemCount: 24, itemLabel: (index) => '$index'),
      ],
      selection: const [8],
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(pickerStyle: style),
  ),
  'icon button': (
    (style) => BacklitIconButton(
      style: style,
      icon: const BacklitIcon(BacklitIcons.home),
      semanticLabel: 'Home',
      isSelected: true,
      onPressed: _none,
    ),
    (theme, style) => theme.copyWith(iconButtonStyle: style),
  ),
  'radio': (
    (style) => BacklitRadio<int>(
      style: style,
      value: 1,
      groupValue: 1,
      onChanged: _any,
      label: const Text('Mornings'),
    ),
    (theme, style) => theme.copyWith(radioStyle: style),
  ),
  'segmented button': (
    (style) => BacklitSegmentedButton<int>(
      style: style,
      segments: const [
        BacklitSegment(value: 1, label: 'List'),
        BacklitSegment(value: 2, label: 'Board'),
      ],
      value: 1,
      onChanged: _any,
    ),
    (theme, style) => theme.copyWith(segmentedStyle: style),
  ),
  'chip': (
    (style) => BacklitChip(
      style: style,
      label: const Text('Open'),
      selected: true,
      onSelected: _any,
    ),
    (theme, style) => theme.copyWith(chipStyle: style),
  ),
  'list row': (
    (style) => BacklitListTile(
      style: style,
      title: const Text('Every week'),
      selected: true,
      onTap: _none,
    ),
    (theme, style) => theme.copyWith(listTileStyle: style),
  ),
  'progress bar': (
    (style) => BacklitProgressBar(style: style, value: 0.7),
    (theme, style) => theme.copyWith(progressStyle: style),
  ),
  'spinner': (
    (style) => BacklitSpinner(style: style),
    (theme, style) => theme.copyWith(progressStyle: style),
  ),
  'avatar': (
    (style) => BacklitAvatar(style: style, initials: 'MR', active: true),
    (theme, style) => theme.copyWith(avatarStyle: style),
  ),
  'badge': (
    (style) => BacklitBadge(style: style, label: '4', active: true),
    (theme, style) => theme.copyWith(badgeStyle: style),
  ),
  'tag': (
    (style) =>
        BacklitTag(style: style, label: const Text('Running'), active: true),
    (theme, style) => theme.copyWith(tagStyle: style),
  ),
  'timeline': (
    (style) => BacklitTimeline(
      style: style,
      entries: const [
        BacklitTimelineEntry(title: Text('Packed')),
        BacklitTimelineEntry(
          title: Text('On its way'),
          status: BacklitTimelineStatus.current,
        ),
      ],
    ),
    (theme, style) => theme.copyWith(timelineStyle: style),
  ),
  'chat bubble': (
    (style) => BacklitChatBubble(
      style: style,
      side: BacklitChatSide.outgoing,
      text: 'All six of them.',
      time: _day,
      status: BacklitChatStatus.sending,
    ),
    (theme, style) => theme.copyWith(chatBubbleStyle: style),
  ),
  'carousel': (
    (style) => BacklitCarousel(
      style: style,
      itemCount: 3,
      height: 80,
      itemBuilder: (context, index) => const SizedBox.expand(),
    ),
    (theme, style) => theme.copyWith(carouselStyle: style),
  ),
  'meter': (
    (style) => BacklitMeter(style: style, value: 0.7, semanticLabel: 'Storage'),
    (theme, style) => theme.copyWith(meterStyle: style),
  ),
  'sound bars': (
    (style) => BacklitSoundBars.recording(0.7, style: style),
    (theme, style) => theme.copyWith(soundBarsStyle: style),
  ),
  'slide to confirm': (
    (style) => BacklitSlideToConfirm(
      style: style,
      label: 'Slide to pay',
      onConfirm: _none,
    ),
    (theme, style) => theme.copyWith(confirmStyle: style),
  ),
  'work mark': (
    (style) => BacklitWorkMark(style: style, state: RawWorkState.working),
    (theme, style) => theme.copyWith(workMarkStyle: style),
  ),
};

/// The most colour of any point, with the pointer over the part and the main
/// button held down.
Future<int> _colour(
  WidgetTester tester,
  Widget part, {
  BacklitEffects app = BacklitEffects.full,
  BacklitThemeData Function(BacklitThemeData theme)? kind,
}) async {
  final theme = BacklitThemeData.dark(effects: app);
  await tester.pumpWidget(
    BacklitApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      theme: kind == null ? theme : kind(theme),
      home: Center(
        child: RepaintBoundary(
          key: _shot,
          child: BacklitWall(
            isBounded: false,
            child: Padding(
              padding: const EdgeInsets.all(60),
              child: SizedBox(
                width: 380,
                child: Center(heightFactor: 1, child: part),
              ),
            ),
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
  setUpAll(backlitLoadFonts);
  setUp(() async {
    await TestWidgetsFlutterBinding.instance.runAsync(BacklitProgram.load);
  });

  for (final MapEntry(key: name, value: (part, kind)) in _parts.entries) {
    testWidgets('the light of the $name is turned down in three places', (
      tester,
    ) async {
      expect(await _colour(tester, part(null)), greaterThan(20));
      expect(
        await _colour(tester, part(null), app: BacklitEffects.plain),
        _isGrey,
        reason: 'none in the app',
      );
      expect(
        await _colour(tester, part(null), kind: (theme) => kind(theme, _plain)),
        _isGrey,
        reason: 'none for its kind',
      );
      expect(
        await _colour(tester, part(_plain)),
        _isGrey,
        reason: 'none for the part',
      );
      expect(
        await _colour(
          tester,
          part(null),
          app: BacklitEffects.plain,
          kind: (theme) => kind(theme, _full),
        ),
        greaterThan(20),
        reason: 'its kind over the app',
      );
      expect(
        await _colour(
          tester,
          part(_full),
          app: BacklitEffects.plain,
          kind: (theme) => kind(theme, _plain),
        ),
        greaterThan(20),
        reason: 'the part over its kind',
      );
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
