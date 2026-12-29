import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/tone.dart' show GlassToneLayer;

import 'scene.dart';

// A grey that darkens what lies under it by a step needs a copy of the screen in every frame that is drawn, on a phone more work than all the
// rest of a long list. Where the ground is known it is a plain colour, the one the step comes to: the placeholder of a search field without
// glass, whose own pane is opaque, and a filled field on a page or a card.
void main() {
  SceneBinding.instance;

  const white = Color(0xFFFFFFFF),
      black = Color(0xFF000000),
      grey = Color(0xFFF2F2F7);

  // The letters of a test's font are squares: a placeholder of them shows its colour whole.
  const words = 'XXXX';

  Future<void> show(
    WidgetTester t,
    Widget body, {
    Color? page = white,
    Brightness brightness = Brightness.light,
  }) async {
    t.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
    await ready(t, size: const Size(402, 300));
    await t.pumpWidget(
      GlassApp(
        pageColor: page,
        home: Align(
          alignment: Alignment.topCenter,
          child: Padding(padding: const EdgeInsets.all(16), child: body),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Widget search({GlassKind kind = GlassKind.regular}) => GlassSettings(
    glass: false,
    child: GlassSearchField(hintText: words, kind: kind),
  );

  // Inside the second letter.
  Offset letter(WidgetTester t) {
    final box = t.getRect(find.text(words));
    return box.centerLeft + Offset(box.width * .375, 0);
  }

  Matcher near(int r, int g, int b, {int by = 1}) => predicate<List<int>>(
    (c) =>
        (c[0] - r).abs() <= by &&
        (c[1] - g).abs() <= by &&
        (c[2] - b).abs() <= by,
    'within $by of $r, $g, $b',
  );

  group('a search field without glass', () {
    for (final (brightness, page, colour) in [
      (Brightness.light, white, 153),
      (Brightness.dark, black, 97),
    ]) {
      for (final (on, wrap) in <(String, Widget Function(Widget))>[
        ('a page', (field) => field),
        ('a card', (field) => GlassCard(child: field)),
      ]) {
        for (final used in [false, true]) {
          testWidgets(
            'has its placeholder in a plain grey on $on, ${brightness.name}${used ? ', in use' : ''}',
            (t) async {
              await show(t, wrap(search()), page: page, brightness: brightness);
              if (used) {
                await t.tap(find.byType(GlassSearchField));
                await t.pumpAndSettle();
              }
              expect(
                (await see(t)).colour(letter(t)),
                near(colour, colour, colour, by: 0),
              );
              expect(copies(t), isEmpty);
            },
          );
        }
      }
    }

    testWidgets('has it on a sheet too', (t) async {
      await show(
        t,
        GlassSheet(
          open: true,
          heights: const [.9],
          content: (_) =>
              Padding(padding: const EdgeInsets.all(16), child: search()),
          child: const SizedBox.expand(),
        ),
      );
      expect((await see(t)).colour(letter(t)), near(153, 153, 153, by: 0));
    });

    testWidgets('keeps the step where it is glass', (t) async {
      await show(t, const GlassSearchField(hintText: words));
      expect(copies(t), isNotEmpty);
    });
  });

  group('a filled field', () {
    for (final (on, page, wrap, colour)
        in <(String, Color, Widget Function(Widget), (int, int, int))>[
          ('a white page', white, (f) => f, (224, 224, 224)),
          ('a grey page', grey, (f) => f, (211, 211, 216)),
          ('a card', grey, (f) => GlassCard(child: f), (224, 224, 224)),
        ]) {
      testWidgets('is a plain shade on $on', (t) async {
        await show(t, wrap(const GlassTextField(hintText: words)), page: page);
        final box = t.getRect(find.byType(GlassTextField));
        expect(
          (await see(t)).colour(box.centerRight - const Offset(24, 0)),
          near(colour.$1, colour.$2, colour.$3),
        );
        expect(copies(t), isEmpty);
      });
    }

    testWidgets('is a step from a page whose colour nobody tells', (t) async {
      const picture = Color(0xFF406080);
      await show(
        t,
        const ColoredBox(
          color: picture,
          child: GlassTextField(hintText: words),
        ),
        page: null,
      );
      final box = t.getRect(find.byType(GlassTextField));
      expect(
        (await see(t)).colour(box.centerRight - const Offset(24, 0)),
        near(0x40 - 31, 0x60 - 31, 0x80 - 31),
      );
    });
  });
}

/// What on the screen the renderer needs a copy of the screen for: words and shapes painted with a blend that no renderer does on its own, and
/// words with a layer of their own on glass. It paints everything once more to hear that, so a picture is taken before it.
List<String> copies(WidgetTester t) {
  final found = <String>[];
  bool plain(BlendMode mode) => mode.index <= BlendMode.modulate.index;
  for (final text in t.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  )) {
    final ink = text.text.style?.foreground;
    if (ink != null && !plain(ink.blendMode)) {
      found.add('words: ${ink.blendMode.name}');
    }
  }
  final heard = _Ear(), painting = TestRecordingPaintingContext(heard);
  final root = t.renderObject(find.byType(GlassApp));
  painting.paintChild(root, Offset.zero);
  for (final mode in heard.modes) {
    if (!plain(mode)) found.add('a shape: ${mode.name}');
  }
  void walk(Layer? layer) {
    for (var l = layer; l != null; l = l.nextSibling) {
      if (l is GlassToneLayer) found.add('a layer: $l');
      if (l is ContainerLayer) walk(l.firstChild);
    }
  }

  walk(t.binding.renderViews.first.debugLayer);
  return found;
}

// Hears the blends of what is painted and paints nothing.
class _Ear implements Canvas {
  final modes = <BlendMode>[];

  @override
  void noSuchMethod(Invocation call) => modes.addAll([
    for (final paint in call.positionalArguments.whereType<Paint>())
      paint.blendMode,
  ]);

  @override
  int getSaveCount() => 1;

  @override
  Float64List getTransform() => Matrix4.identity().storage;

  @override
  Rect getLocalClipBounds() => Rect.largest;

  @override
  Rect getDestinationClipBounds() => Rect.largest;
}
