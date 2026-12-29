// A style's side and its shadows reach every box: the width of the line, and
// shadows in place of the part's own. What has no box takes neither.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

import 'support.dart';

const _ink = Color(0xFF7A1FA2), _under = Color(0xFF00A5C8);
const _side = BorderSide(color: _ink, width: 3);
const _shadow = BoxShadow(color: _under, offset: Offset(5, 5));
const _style = HyperStyle(
  side: WidgetStatePropertyAll(_side),
  shadows: WidgetStatePropertyAll([_shadow]),
);

final _theme = HyperThemeData.light().copyWith(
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

/// The faces with the line of the style in [part].
List<HyperFace> _rims(WidgetTester tester, Finder part) => [
  for (final surface in tester.widgetList<HyperSurface>(
    find.descendant(
      of: part,
      matching: find.byType(HyperSurface),
      matchRoot: true,
    ),
  ))
    if (surface.face.rim == _side) surface.face,
];

void main() {
  final boxes = <String, Widget>{
    'button': const HyperButton(onPressed: _none, child: Text('Send')),
    'main button': const HyperButton.primary(
      onPressed: _none,
      child: Text('Send'),
    ),
    'banner': const HyperBanner(message: Text('Sync is paused')),
    'card': const HyperCard(child: Text('Harbour film')),
    'chip': const HyperChip(label: Text('Late')),
    'tag': const HyperTag(label: Text('Late')),
    'field': const HyperTextField(hintText: 'Name'),
    'select': const HyperSelect<int>(
      items: [HyperSelectItem(value: 1, label: 'Room 1')],
      value: 1,
      onChanged: _any,
    ),
    'segments': const HyperSegmentedButton<int>(
      segments: [
        HyperSegment(value: 0, label: 'Day'),
        HyperSegment(value: 1, label: 'Week'),
      ],
      value: 0,
      onChanged: _any,
    ),
  };
  for (final MapEntry(key: name, value: part) in boxes.entries) {
    testWidgets('$name has the side and the shadows', (tester) async {
      await show(tester, part, theme: _theme);
      final rims = _rims(tester, find.byWidget(part));
      expect(rims, hasLength(1));
      expect(rims.single.shadows, const [_shadow]);
    });
  }

  final bare = <String, Widget>{
    'button of words': const HyperButton.text(
      onPressed: _none,
      child: Text('Send'),
    ),
    'plain icon button': const HyperIconButton.plain(
      onPressed: _none,
      icon: HyperIcon(HyperIcons.close),
      semanticLabel: 'Close',
    ),
    'link': const HyperLink(onPressed: _none, child: Text('More')),
    'row': const HyperListTile(title: Text('Harbour film'), onTap: _none),
    'calendar': HyperCalendar(
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      currentDate: DateTime(2026, 6, 16),
      selectedDate: DateTime(2026, 6, 18),
      onDateChanged: _any,
    ),
  };
  for (final MapEntry(key: name, value: part) in bare.entries) {
    testWidgets('$name takes neither from the theme', (tester) async {
      await show(tester, part, theme: _theme);
      expect(_rims(tester, find.byWidget(part)), isEmpty);
    });
  }

  testWidgets('a button of words with a style of its own has both', (
    tester,
  ) async {
    const part = HyperButton.text(
      onPressed: _none,
      style: _style,
      child: Text('Send'),
    );
    await show(tester, part);
    expect(_rims(tester, find.byWidget(part)), hasLength(1));
  });

  testWidgets('the line is 3 wide, the shadow round the box', (tester) async {
    const part = HyperCard(
      style: HyperStyle(
        side: WidgetStatePropertyAll(_side),
        shadows: WidgetStatePropertyAll([_shadow]),
        // Clear: the shadow must not show through it.
        backgroundColor: WidgetStatePropertyAll(Color(0x00FFFFFF)),
      ),
      child: SizedBox(width: 200, height: 80),
    );
    await show(tester, part, theme: HyperThemeData.light());
    final box = tester.getRect(find.byWidget(part));
    final y = box.center.dy.floorToDouble();
    final picture = await seen(tester);
    Color at(double x) => colorAt(tester, picture, Offset(x, y));
    expect(near(at(box.left + 0.5), _ink), isTrue);
    expect(near(at(box.left + 2.5), _ink), isTrue);
    expect(near(at(box.left + 6.5), _ink), isFalse);
    expect(near(at(box.left + 6.5), _under), isFalse);
    expect(near(at(box.right + 2.5), _under), isTrue);
  });

  testWidgets('a field in use and one in error keep their colour', (
    tester,
  ) async {
    Future<Color> line({String? errorText, bool focused = false}) async {
      await show(
        tester,
        HyperTextField(errorText: errorText, autofocus: focused),
        theme: _theme,
      );
      await tester.pump(const Duration(milliseconds: 400));
      return tester
          .widgetList<HyperSurface>(find.byType(HyperSurface))
          .map((surface) => surface.face.rim)
          .nonNulls
          .single
          .color;
    }

    expect(await line(), _ink);
    expect(await line(errorText: 'At most 8 letters'), isNot(_ink));
    await tester.pumpWidget(const SizedBox());
    expect(await line(focused: true), isNot(_ink));
  });

  testWidgets('a side of no style takes the line away', (tester) async {
    const part = HyperCard(
      style: HyperStyle(side: WidgetStatePropertyAll(BorderSide.none)),
      child: SizedBox(width: 200, height: 80),
    );
    await show(tester, part, theme: HyperThemeData.light());
    final face = tester
        .widget<HyperSurface>(
          find
              .descendant(
                of: find.byWidget(part),
                matching: find.byType(HyperSurface),
              )
              .first,
        )
        .face;
    expect(face.rim, BorderSide.none);
  });
}

void _none() {}
void _any(Object? value) {}
