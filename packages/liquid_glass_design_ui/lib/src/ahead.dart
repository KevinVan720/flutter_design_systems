import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'ahead_none.dart' if (dart.library.js_interop) 'ahead_web.dart' as layer;
import 'around_none.dart' if (dart.library.js_interop) 'around_web.dart';
import 'lull.dart';
import 'programs.dart';
import 'warm_up.dart';

/// Programs made ahead in WebKit, with nobody waiting for them.
///
/// A browser compiles a program when something is first drawn with it, and WebKit has the page stand still meanwhile. The layer in
/// `assets/programs_ahead.js` lets it make them beside the page: a dry pass draws what needs them into a picture nobody sees, the layer leaves those
/// draws out, and the programs come. Each is then drawn with once, for what the graphics card itself makes of it at its first drawing.
///
/// What it draws, and in which order, is the warm-up's list. An app in a page of others, such as an example in an article, has that warm-up alone.
/// What a drawing leaves behind, its pictures and shaders, is the garbage collector's.
abstract final class Ahead {
  // The first page's glass, which has to wait for its shaders. For its words and fills that page asks itself, all at once, as it is drawn: they are
  // a dozen, and a list had an iPhone make twice as many before it showed anything, .7 s later.
  static const _first = {
    GlassProgram.lens,
    GlassProgram.still,
    GlassProgram.blur,
  };

  // How many are made at a time. While the first page waits it is as many as a page would ask for; later few, as a phone that has too much to do
  // takes the page's graphics away.
  static const _atOnce = 4, _atFirst = 16;

  /// Whether programs may be made ahead here.
  static bool get may => layer.may && !embedded;

  /// Brings the layer. Whether it is there.
  static Future<bool> ready() => _there();

  /// Asks for the programs of the first page's glass.
  static Future<void> first() async {
    if (!await _there()) return;
    layer.atOnce = _atFirst;
    final page = _page(), image = page.toImageSync(64, 64);
    final rec = ui.PictureRecorder(), c = ui.Canvas(rec), size = WarmUp.size;
    for (final (:program, :draw, onPage: _) in WarmUp.drawings(image)) {
      if (!_first.contains(program)) continue;
      c.drawImage(
        _drawing(draw).toImageSync(size.width.toInt(), size.height.toInt()),
        ui.Offset.zero,
        ui.Paint(),
      );
    }
    await _read(rec.endRecording(), dry: true);
  }

  /// Until all that was asked for is there, a second and a half at most.
  static Future<void> settled() async {
    final clock = Stopwatch()..start();
    while (layer.left > 0 && clock.elapsedMilliseconds < 1500) {
      await _pause(8);
    }
  }

  /// All of the list, in its order. Once they are there each is drawn with while nobody does anything, beside the page and on it: the graphics card
  /// makes itself ready for each of the two when it is first drawn to. [trial] is drawn under the page. Tells whether that was possible here.
  static Future<bool> rest(
    ValueNotifier<void Function(ui.Canvas)?> trial,
  ) async {
    if (!await _there()) return false;
    layer.atOnce = _atOnce;
    layer.yields = true;
    final binding = WidgetsBinding.instance, clock = Stopwatch()..start();
    // The first page first: until nothing of it is on its way.
    for (var calm = 0; calm < 2 && clock.elapsedMilliseconds < 1500;) {
      await _pause(30);
      calm = binding.hasScheduledFrame ? 0 : calm + 1;
    }
    final page = _page(),
        image = page.toImageSync(64, 64),
        all = WarmUp.drawings(image);
    // The picture in them is made for good first: a dry pass would leave it empty, and it stays.
    await _read(
      _drawing((c) => c.drawImage(image, ui.Offset.zero, ui.Paint())),
    );

    // A finger, a key or words that arrive stop it until there has been none for a second. What never rests, such as a caret or a spinner, puts it off
    // for three seconds at most.
    final lull = Lull(null, const Duration(seconds: 3), true);
    Future<void> quiet({bool soon = true}) =>
        lull.next(soon: soon, waits: () => trial.value = null);

    // Asks for the programs of [some], all at once: they are made beside the page, where nobody waits for them.
    Future<void> ask(Iterable<WarmUpDrawing> some) async {
      for (final (program: _, :draw, :onPage) in some) {
        if (clock.elapsedMilliseconds >= 5) {
          await _pause(17);
          clock.reset();
        }
        // What is drawn on the page has others there, for which its frame waits.
        if (onPage) continue;
        await _read(
          _asOne(_drawing(isSoft(draw) ? (c) => draw(c..scale(_odd)) : draw)),
          dry: true,
        );
      }
    }

    Future<void> made() async {
      while (layer.left > 0) {
        await _pause(20);
      }
    }

    Future<void> use(Iterable<WarmUpDrawing> some) async {
      for (final (:program, :draw, :onPage) in some) {
        if (!onPage) {
          await quiet();
          trial.value = null;
          await _read(_asOne(_drawing(draw)));
          await _pause(17);
        }
        for (final inLayer in [false, if (onPage) true]) {
          await quiet(soon: !onPage);
          trial.value = (c) => _underThePage(c, draw, inLayer: inLayer);
          await binding.endOfFrame;
          await _pause(4);
          // A glass keeps the graphics card for longer than a frame. The next one waits for it, so that a touch comes in between.
          if (program == null) continue;
          await _read(_drawing((_) {}));
          await _pause(17);
        }
      }
    }

    // The glass at the head of the list, with which every touch draws, goes first and by itself: what is drawn with for the first time waits for all
    // that is being made.
    final head = all.indexWhere((one) => one.program == null),
        glass = all.take(head),
        others = all.skip(head);
    clock.reset();
    await _read(_asOne(_drawing(_eye)), dry: true);
    await ask(glass);
    await made();
    await use(glass);
    await ask(others);
    await made();
    await use(others.where((one) => !one.onPage));
    // The page itself waits for the programs of these, for a fifth of a second each. Beside a spinner that would be seen, so they wait for its end.
    await use(others.where((one) => one.onPage));
    trial.value = null;
    lull.dispose();
    image.dispose();
    page.dispose();
    layer.through();
    return true;
  }

  // A scale nothing is drawn at. The engine keeps a blurred shape, by its form and scale, for all that is drawn alike; the one of a dry pass is
  // empty, so it must be like none.
  static const _odd = .987;

  /// Whether [draw] has a blurred shape in it.
  @visibleForTesting
  static bool isSoft(void Function(ui.Canvas) draw) {
    final eyes = _Eyes();
    draw(eyes);
    return eyes.soft;
  }

  // Whether the layer stands between the engine and the graphics card. It comes there with the first reading at the latest, also where frames were
  // drawn before it was loaded.
  static Future<bool> _there() async {
    if (!may || !await layer.bring()) return false;
    if (!layer.on) await _read(_drawing((_) {}), dry: true);
    return layer.on;
  }

  static ui.Picture _page() => _drawing((c) => c.drawPaint(ui.Paint()));

  static ui.Picture _drawing(void Function(ui.Canvas) draw) {
    final rec = ui.PictureRecorder();
    draw(ui.Canvas(rec));
    return rec.endRecording();
  }

  // [picture] in a picture of its own, as large as the drawings are.
  static ui.Picture _asOne(ui.Picture picture) {
    final size = WarmUp.size;
    return _drawing(
      (c) => c.drawImage(
        picture.toImageSync(size.width.toInt(), size.height.toInt()),
        ui.Offset.zero,
        ui.Paint(),
      ),
    );
  }

  // Has [picture] drawn: a pixel of it is read back, which waits for all of it. The layer knows a dry pass by its three pixels.
  static Future<void> _read(ui.Picture picture, {bool dry = false}) async {
    final pixel = picture.toImageSync(1, dry ? 3 : 1);
    if (dry) layer.dry = true;
    await pixel.toByteData();
    if (dry) layer.dry = false;
    pixel.dispose();
    picture.dispose();
  }

  static void _underThePage(
    ui.Canvas c,
    void Function(ui.Canvas) draw, {
    required bool inLayer,
  }) {
    c.drawColor(const ui.Color(0xFFEEEEEE), ui.BlendMode.src);
    if (inLayer) {
      c.saveLayer(null, ui.Paint()..color = const ui.Color(0x80000000));
    }
    c.save();
    draw(c);
    c.restore();
    if (inLayer) c.restore();
    _eye(c);
  }

  // The browser leaves out what lies under a page that covers it all, unless something looks at it: this does.
  static void _eye(ui.Canvas c) => c
    ..scale(2)
    ..drawCircle(
      const ui.Offset(30, 20),
      10,
      ui.Paint()
        ..color = const ui.Color(0x80000000)
        ..blendMode = ui.BlendMode.difference,
    );

  static Future<void> _pause(int milliseconds) =>
      Future<void>.delayed(Duration(milliseconds: milliseconds));
}

// Looks at what is drawn, and draws nothing.
class _Eyes implements ui.Canvas {
  bool soft = false;

  @override
  Object? noSuchMethod(Invocation call) {
    if (call.memberName == #drawShadow ||
        call.positionalArguments.any(
          (one) => one is ui.Paint && one.maskFilter != null,
        )) {
      soft = true;
    }
    return null;
  }
}
