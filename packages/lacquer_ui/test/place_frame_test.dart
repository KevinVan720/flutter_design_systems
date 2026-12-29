// The chosen place of a bar, a rail or a side column stands on nothing: the line inlaid in its tile goes all the way
// round. A chosen tab stands on its bar's rule, and its line is open at the foot.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../example/lib/presets/lacquer_presets.dart';

const _frame = ValueKey('frame');

const _places = [
  LacquerDestination(icon: Icon(LucideIcons.bookOpen), label: Text('Books')),
  LacquerDestination(icon: Icon(LucideIcons.user), label: Text('Readers')),
  LacquerDestination(icon: Icon(LucideIcons.settings), label: Text('Settings')),
];

final _parts = <String, Widget Function(LacquerStyle? style)>{
  'bar': (style) => LacquerNavigationBar(
    style: style,
    destinations: _places,
    selectedIndex: 1,
    onDestinationSelected: (_) {},
  ),
  'rail': (style) => LacquerNavigationRail(
    style: style,
    destinations: _places,
    selectedIndex: 1,
    onDestinationSelected: (_) {},
  ),
  'side column': (style) => LacquerNavigationDrawer(
    style: style,
    destinations: _places,
    selectedIndex: 1,
    onDestinationSelected: (_) {},
  ),
};

/// The picture of [part] in [theme].
class _Picture {
  const _Picture(this.pixels, this.width, this.height, this.colors);

  final Uint8List pixels;
  final int width, height;
  final LacquerColors colors;

  static Future<_Picture> of(
    WidgetTester tester,
    LacquerThemeData theme,
    Widget part, {
    TextDirection direction = TextDirection.ltr,
    Future<void> Function()? then,
  }) async {
    tester.view.physicalSize = const Size(402, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      LacquerApp(
        theme: theme,
        darkTheme: theme,
        debugShowCheckedModeBanner: false,
        home: Directionality(
          textDirection: direction,
          child: ColoredBox(
            color: theme.colors.background,
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: RepaintBoundary(key: _frame, child: part),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await then?.call();
    final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_frame));
    return (await tester.runAsync(() async {
      final image = await box.toImage();
      final data = await image.toByteData();
      final picture = _Picture(
        data!.buffer.asUint8List(),
        image.width,
        image.height,
        theme.colors,
      );
      image.dispose();
      return picture;
    }))!;
  }

  /// Whether the pixel at [x], [y] is of the chosen one's lacquer.
  bool red(int x, int y) {
    final c = colors.lacquer, i = (y * width + x) * 4;
    final off =
        (pixels[i] - c.r * 255).abs() +
        (pixels[i + 1] - c.g * 255).abs() +
        (pixels[i + 2] - c.b * 255).abs();
    return off <= 24;
  }

  /// The colour at [x], [y].
  int at(int x, int y) =>
      ByteData.sublistView(pixels).getUint32((y * width + x) * 4);

  /// The box of the tile.
  Rect get tile {
    var box = Rect.zero;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (!red(x, y)) continue;
        final dot = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
        box = box == Rect.zero ? dot : box.expandToInclude(dot);
      }
    }
    return box;
  }

  /// How deep in from the tile's edge at [from] its line runs, [step] by step;
  /// null: there is none.
  int? line((int, int) from, (int, int) step) {
    for (var i = 1; i <= 8; i++) {
      if (!red(from.$1 + step.$1 * i, from.$2 + step.$2 * i)) return i;
    }
    return null;
  }
}

void main() {
  setUpAll(lacquerLoadFonts);

  for (final MapEntry(key: name, value: part) in _parts.entries) {
    testWidgets('$name: the line goes round the chosen place', (tester) async {
      for (final preset in lacquerPresets) {
        for (final brightness in Brightness.values) {
          final theme = preset.theme(brightness);
          if (!theme.trim.filet) continue;
          for (final direction in TextDirection.values) {
            final picture = await _Picture.of(
              tester,
              theme,
              part(null),
              direction: direction,
            );
            final reason =
                '${preset.id}, ${brightness.name}, ${direction.name}';
            final tile = picture.tile;
            expect(tile.width, greaterThan(40), reason: reason);
            // A third in from the end, clear of the studs in the middle.
            final x = tile.left.round() + tile.width ~/ 3;
            final head = picture.line((x, tile.top.round()), (0, 1));
            final foot = picture.line((x, tile.bottom.round() - 1), (0, -1));
            expect(head, isNotNull, reason: reason);
            expect(foot, isNotNull, reason: '$reason: the foot');
            expect(foot, closeTo(head!, 1), reason: reason);
          }
        }
      }
    });

    testWidgets('$name: an outline of the app stays', (tester) async {
      final theme = LacquerThemeData.light();
      final picture = await _Picture.of(
        tester,
        theme,
        part(
          const LacquerStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
        ),
      );
      final tile = picture.tile;
      for (final y in [tile.top.round() + 1, tile.bottom.round() - 2]) {
        expect(picture.red(tile.left.round() + 2, y), isFalse);
        expect(picture.red(tile.right.round() - 3, y), isFalse);
      }
      final x = tile.left.round() + tile.width ~/ 3;
      expect(picture.line((x, tile.bottom.round() - 1), (0, -1)), isNotNull);
    });
  }

  for (final MapEntry(key: name, value: part) in _parts.entries) {
    testWidgets('$name: the line runs along a cut corner', (tester) async {
      final picture = await _Picture.of(
        tester,
        LacquerThemeData.light(),
        part(
          LacquerStyle(
            shape: WidgetStatePropertyAll(
              BeveledRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),
      );
      // From the middle of a cut, five in on both sides, straight inward.
      final tile = picture.tile.deflate(5);
      final head = (tile.left.round(), tile.top.round());
      final foot = (tile.right.round() - 1, tile.bottom.round() - 1);
      expect(picture.line(head, (1, 1)), inInclusiveRange(1, 3));
      expect(picture.line(foot, (-1, -1)), inInclusiveRange(1, 3));
    });
  }

  for (final MapEntry(key: name, value: part) in _parts.entries) {
    testWidgets('$name: focus stands clear of the line', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      for (final preset in lacquerPresets) {
        for (final brightness in Brightness.values) {
          final theme = preset.theme(brightness);
          final reason = '${preset.id}, ${brightness.name}';
          final picture = await _Picture.of(
            tester,
            theme,
            part(null),
            then: () async {
              final words = tester.getCenter(find.text('Readers'));
              for (var i = 0; i < 4; i++) {
                await tester.sendKeyEvent(LogicalKeyboardKey.tab);
                await tester.pumpAndSettle();
                if (primaryFocus!.rect.contains(words)) return;
              }
              fail('$reason: the chosen place takes no focus');
            },
          );
          await tester.pumpWidget(const SizedBox());
          final tile = picture.tile;
          // Off the middle, where a rich line has a stud.
          final y = tile.center.dy.round() - 6;
          if (name == 'side column') {
            // The marks in the tile's first twelve pixels, each with where it
            // begins and where it ends.
            final marks = <(int, int)>[];
            for (var i = 1; i < 12; i++) {
              if (picture.red(tile.left.round() + i, y)) continue;
              if (marks.isNotEmpty && marks.last.$2 == i - 1) {
                marks.last = (marks.last.$1, i);
              } else {
                marks.add((i, i));
              }
            }
            expect(marks, hasLength(theme.trim.filet ? 2 : 1), reason: reason);
            if (theme.trim.filet) {
              expect(marks[1].$1 - marks[0].$2, greaterThan(2), reason: reason);
            }
          } else {
            // Beside the tile, over the bar's ground.
            final ground = picture.at(tile.left.round() - 3, y);
            expect(picture.at(tile.left.round() - 12, y), ground);
            expect(
              [
                for (var i = 4; i < 12; i++)
                  picture.at(tile.left.round() - i, y),
              ],
              contains(isNot(ground)),
              reason: reason,
            );
          }
        }
      }
    });
  }

  testWidgets('a chosen tab is open at its foot', (tester) async {
    final picture = await _Picture.of(
      tester,
      LacquerThemeData.light(),
      LacquerTabBar<int>(
        value: 0,
        onChanged: (_) {},
        tabs: const [
          LacquerSegment(value: 0, label: Text('Details')),
          LacquerSegment(value: 1, label: Text('Comments')),
        ],
      ),
    );
    final tile = picture.tile;
    final x = tile.left.round() + tile.width ~/ 3;
    expect(picture.line((x, tile.top.round()), (0, 1)), isNotNull);
    expect(picture.line((x, tile.bottom.round() - 1), (0, -1)), isNull);
  });
}
