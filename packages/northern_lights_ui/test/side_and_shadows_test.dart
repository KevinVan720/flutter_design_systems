// A style's side and its shadows reach every box: the width of the line, and
// shadows in place of the part's own, both under the light. What has no box
// takes neither.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';

const _ink = Color(0xFF7A1FA2), _under = Color(0xFF00A5C8);
const _side = BorderSide(color: _ink, width: 3);
const _shadow = BoxShadow(color: _under, offset: Offset(5, 5));
const _style = AuroraStyle(
  side: WidgetStatePropertyAll(_side),
  shadows: WidgetStatePropertyAll([_shadow]),
);

AuroraThemeData _all(AuroraThemeData theme) => theme.copyWith(
  bannerStyle: _style,
  buttonStyle: _style,
  calendarStyle: _style,
  cardStyle: _style,
  chipStyle: _style,
  iconButtonStyle: _style,
  linkStyle: _style,
  listTileStyle: _style,
  segmentedStyle: _style,
  selectStyle: _style,
  tagStyle: _style,
  textFieldStyle: _style,
);

final _shot = GlobalKey();

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  AuroraThemeData? theme,
}) async {
  await tester.pumpWidget(
    AuroraApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      theme: theme ?? AuroraThemeData.dark(),
      home: RepaintBoundary(
        key: _shot,
        child: ColoredBox(
          color: (theme ?? AuroraThemeData.dark()).colors.ground,
          child: SizedBox.expand(
            child: Center(
              child: SizedBox(
                width: 240,
                child: Center(heightFactor: 1, child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

/// The colour at each of [places] of the window.
Future<List<Color>> _at(WidgetTester tester, List<Offset> places) async {
  final box =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final (width, data) = (await tester.runAsync(() async {
    final image = await box.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = image.width;
    image.dispose();
    return (width, bytes!);
  }))!;
  return [
    for (final place in places)
      () {
        final i = (place.dy.floor() * width + place.dx.floor()) * 4;
        return Color.fromARGB(
          data.getUint8(i + 3),
          data.getUint8(i),
          data.getUint8(i + 1),
          data.getUint8(i + 2),
        );
      }(),
  ];
}

bool _near(Color a, Color b, {double by = 0.02}) =>
    (a.r - b.r).abs() < by && (a.g - b.g).abs() < by && (a.b - b.b).abs() < by;

/// The faces with the line of the style in [part].
List<AuroraFace> _rims(WidgetTester tester, Finder part) => [
  for (final surface in tester.widgetList<AuroraSurface>(
    find.descendant(
      of: part,
      matching: find.byType(AuroraSurface),
      matchRoot: true,
    ),
  ))
    if (surface.face.rim == _side) surface.face,
];

void _none() {}
void _any(Object? value) {}

void main() {
  setUpAll(() => AuroraProgram.load());

  final boxes = <String, Widget>{
    'button': const AuroraButton(onPressed: _none, child: Text('Send')),
    'main button': const AuroraButton.primary(
      onPressed: _none,
      child: Text('Send'),
    ),
    'icon button': const AuroraIconButton(
      onPressed: _none,
      icon: AuroraIcon(AuroraIcons.close),
      semanticLabel: 'Close',
    ),
    'banner': const AuroraBanner(message: Text('Sync is paused')),
    'card': const AuroraCard(child: Text('Harbour film')),
    'chip': const AuroraChip(label: Text('Late')),
    'tag': const AuroraTag(label: Text('Late')),
    'field': const AuroraTextField(hintText: 'Name'),
    'select': const AuroraSelect<int>(
      items: [AuroraSelectItem(value: 1, label: 'Room 1')],
      value: 1,
      onChanged: _any,
    ),
    'segments': const AuroraSegmentedButton<int>(
      segments: [
        AuroraSegment(value: 0, label: 'Day'),
        AuroraSegment(value: 1, label: 'Week'),
      ],
      value: 0,
      onChanged: _any,
    ),
  };
  for (final MapEntry(key: name, value: part) in boxes.entries) {
    testWidgets('$name has the side and the shadows', (tester) async {
      for (final theme in [AuroraThemeData.dark(), AuroraThemeData.light()]) {
        await _show(tester, part, theme: _all(theme));
        final rims = _rims(tester, find.byWidget(part));
        expect(rims, hasLength(1));
        expect(rims.single.shadows, const [_shadow]);
      }
    });
  }

  final bare = <String, Widget>{
    'button of words': const AuroraButton.text(
      onPressed: _none,
      child: Text('Send'),
    ),
    'plain icon button': const AuroraIconButton.plain(
      onPressed: _none,
      icon: AuroraIcon(AuroraIcons.close),
      semanticLabel: 'Close',
    ),
    'link': const AuroraLink(onPressed: _none, child: Text('More')),
    'row': const AuroraListTile(title: Text('Harbour film'), onTap: _none),
    'calendar': AuroraCalendar(
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      currentDate: DateTime(2026, 6, 16),
      selectedDate: DateTime(2026, 6, 18),
      onDateChanged: _any,
    ),
  };
  for (final MapEntry(key: name, value: part) in bare.entries) {
    testWidgets('$name takes neither from the theme', (tester) async {
      await _show(tester, part, theme: _all(AuroraThemeData.dark()));
      expect(_rims(tester, find.byWidget(part)), isEmpty);
    });
  }

  testWidgets('a button of words with a style of its own has both', (
    tester,
  ) async {
    const part = AuroraButton.text(
      onPressed: _none,
      style: _style,
      child: Text('Send'),
    );
    await _show(tester, part);
    final face = _rims(tester, find.byWidget(part)).single;
    // At rest too, though it has no face of its own then.
    expect(face.opacity, 1);
    expect(face.fill.a, 0);
    final box = tester.getRect(find.byWidget(part));
    final y = box.center.dy;
    final [line, inside, shadow] = await _at(tester, [
      Offset(box.left + 1.5, y),
      Offset(box.left + 8, y),
      Offset(box.right + 2.5, y),
    ]);
    expect(_near(line, _ink), isTrue, reason: '$line');
    expect(_near(inside, AuroraColors.dark.ground), isTrue, reason: '$inside');
    expect(_near(shadow, _under), isTrue, reason: '$shadow');
  });

  testWidgets('the line is 3 wide, the shadow round the box', (tester) async {
    const part = AuroraCard(
      style: AuroraStyle(
        side: WidgetStatePropertyAll(_side),
        shadows: WidgetStatePropertyAll([_shadow]),
        // Clear: the shadow must not show through it.
        backgroundColor: WidgetStatePropertyAll(Color(0x00FFFFFF)),
      ),
      child: SizedBox(width: 200, height: 80),
    );
    await _show(tester, part);
    final box = tester.getRect(find.byWidget(part));
    final y = box.center.dy;
    final [outer, inner, clear, shadow] = await _at(tester, [
      Offset(box.left + 0.5, y),
      Offset(box.left + 2.5, y),
      Offset(box.left + 6.5, y),
      Offset(box.right + 2.5, y),
    ]);
    expect(_near(outer, _ink), isTrue, reason: '$outer');
    expect(_near(inner, _ink), isTrue, reason: '$inner');
    expect(_near(clear, _under), isFalse);
    expect(_near(clear, AuroraColors.dark.ground), isTrue, reason: '$clear');
    expect(_near(shadow, _under), isTrue, reason: '$shadow');
  });

  testWidgets('light lies over the line', (tester) async {
    for (final theme in [AuroraThemeData.dark(), AuroraThemeData.light()]) {
      const part = AuroraButton.primary(
        onPressed: _none,
        style: _style,
        child: Text('Send'),
      );
      await _show(tester, part, theme: theme);
      final box = tester.getRect(find.byWidget(part));
      final [top, bottom, inside] = await _at(tester, [
        Offset(box.center.dx, box.top + 1.5),
        Offset(box.center.dx, box.bottom - 0.5),
        Offset(box.left + 9, box.center.dy),
      ]);
      expect(_near(top, _ink, by: 0.08), isTrue, reason: '$top');
      expect(_near(bottom, _ink, by: 0.15), isFalse, reason: '$bottom');
      // The box under the light has the face it has without a side.
      expect(_near(inside, theme.colors.ground), isFalse, reason: '$inside');
    }
  });

  testWidgets('a field in error has the red of an error, unless the style has '
      'a line for it', (tester) async {
    Future<AuroraFace> face(AuroraStyle style) async {
      final part = AuroraTextField(
        style: style,
        errorText: 'At most 8 letters',
      );
      await _show(tester, part);
      return tester
          .widgetList<AuroraSurface>(
            find.descendant(
              of: find.byWidget(part),
              matching: find.byType(AuroraSurface),
            ),
          )
          .map((surface) => surface.face)
          .firstWhere((face) => face.rim != null);
    }

    expect((await face(_style)).edge, AuroraColors.dark.danger);
    final own = await face(
      AuroraStyle(
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.error)
              ? const BorderSide(color: _under, width: 2)
              : _side,
        ),
      ),
    );
    expect(own.edge, isNull);
    expect(own.rim!.color, _under);
  });

  testWidgets('a side of no style takes the line away', (tester) async {
    const part = AuroraButton(
      onPressed: _none,
      style: AuroraStyle(side: WidgetStatePropertyAll(BorderSide.none)),
      child: Text('Send'),
    );
    await _show(tester, part);
    final box = tester.getRect(find.byWidget(part));
    final [edge, inside] = await _at(tester, [
      Offset(box.center.dx, box.top + 0.5),
      Offset(box.center.dx, box.top + 4),
    ]);
    expect(_near(edge, inside), isTrue, reason: '$edge $inside');
  });
}
