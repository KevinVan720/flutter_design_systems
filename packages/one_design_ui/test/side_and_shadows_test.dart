// A style's side and its shadows reach every box: the width of the line, and
// shadows in place of the part's own. What has no box takes neither.
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

import 'support.dart';

const _ink = Color(0xFF7A1FA2), _under = Color(0xFF00A5C8);
const _side = BorderSide(color: _ink, width: 3);
const _shadow = BoxShadow(color: _under, offset: Offset(5, 5));
const _style = OneStyle(
  side: WidgetStatePropertyAll(_side),
  shadows: WidgetStatePropertyAll([_shadow]),
);

final _theme = OneThemeData.light().copyWith(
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
List<OneFace> _rims(WidgetTester tester, Finder part) => [
  for (final surface in tester.widgetList<OneSurface>(
    find.descendant(
      of: part,
      matching: find.byType(OneSurface),
      matchRoot: true,
    ),
  ))
    if (surface.face.rim == _side) surface.face,
];

void main() {
  final boxes = <String, Widget>{
    'button': const OneButton(onPressed: _none, child: Text('Send')),
    'main button': const OneButton.primary(
      onPressed: _none,
      child: Text('Send'),
    ),
    'banner': const OneBanner(message: Text('Sync is paused')),
    'card': const OneCard(child: Text('Harbour film')),
    'chip': const OneChip(label: Text('Late')),
    'tag': const OneTag(label: Text('Late')),
    'field': const OneTextField(hintText: 'Name'),
    'select': const OneSelect<int>(
      items: [OneSelectItem(value: 1, label: 'Room 1')],
      value: 1,
      onChanged: _any,
    ),
    'segments': const OneSegmentedButton<int>(
      segments: [
        OneSegment(value: 0, label: 'Day'),
        OneSegment(value: 1, label: 'Week'),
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
    'button of words': const OneButton.text(
      onPressed: _none,
      child: Text('Send'),
    ),
    'plain icon button': const OneIconButton.plain(
      onPressed: _none,
      icon: OneIcon(OneIcons.close),
      semanticLabel: 'Close',
    ),
    'link': const OneLink(onPressed: _none, child: Text('More')),
    'row': const OneListTile(title: Text('Harbour film'), onTap: _none),
    'calendar': OneCalendar(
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
    const part = OneButton.text(
      onPressed: _none,
      style: _style,
      child: Text('Send'),
    );
    await show(tester, part);
    expect(_rims(tester, find.byWidget(part)), hasLength(1));
  });

  testWidgets('the line is 3 wide, the shadow round the box', (tester) async {
    const part = OneCard(
      style: OneStyle(
        side: WidgetStatePropertyAll(_side),
        shadows: WidgetStatePropertyAll([_shadow]),
        // Clear: the shadow must not show through it.
        backgroundColor: WidgetStatePropertyAll(Color(0x00FFFFFF)),
      ),
      child: SizedBox(width: 200, height: 80),
    );
    await show(tester, part, theme: OneThemeData.light());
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
        OneTextField(errorText: errorText, autofocus: focused),
        theme: _theme,
      );
      await tester.pump(const Duration(milliseconds: 400));
      return tester
          .widgetList<OneSurface>(find.byType(OneSurface))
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

  testWidgets('the words of a field stand off its box', (tester) async {
    const fields = <String, Widget>{
      'Maya': OneTextField(hintText: 'Maya'),
      'Room 1': OneSelect<int>(
        items: [OneSelectItem(value: 1, label: 'Room 1')],
        value: 1,
        onChanged: _any,
      ),
    };
    for (final MapEntry(key: words, value: part) in fields.entries) {
      Future<double> inset(OneThemeData theme) async {
        await show(tester, part, theme: theme, width: 300);
        return tester.getTopLeft(find.text(words)).dx -
            tester.getTopLeft(find.byWidget(part)).dx;
      }

      expect(await inset(OneThemeData.light()), 0, reason: words);
      expect(await inset(_theme), 12, reason: words);
    }
  });

  testWidgets('a side of no style takes the line away', (tester) async {
    const part = OneCard(
      style: OneStyle(side: WidgetStatePropertyAll(BorderSide.none)),
      child: SizedBox(width: 200, height: 80),
    );
    await show(tester, part, theme: OneThemeData.light());
    final face = tester
        .widget<OneSurface>(
          find
              .descendant(
                of: find.byWidget(part),
                matching: find.byType(OneSurface),
              )
              .first,
        )
        .face;
    expect(face.rim, BorderSide.none);
  });
}

void _none() {}
void _any(Object? value) {}
