part of '../checks.dart';

/// Whether a part that fills the width it is given (a placeholder for text
/// still loading, a progress bar, a divider, a slider) does so wherever an app
/// puts it.
///
/// A box with a height and no width is as wide as its parent makes it. In a
/// [ListView], or a [Column] that stretches its children, that is the whole
/// width; in a [Column] that lines them up at the start it is nothing, and the
/// part isn't there. The check lays [part] out in each: a [Column] from its
/// start, one that stretches, a [ListView], and an [Expanded] in a [Row]. For
/// each it reads whether the part throws, is as wide as the room, and draws
/// anything:
///
/// - `in a Column from its start: 0 wide where there is room for 360`.
/// - `in a ListView: draws nothing`.
///
/// A [Row] tells its children no width. Flutter's own divider draws nothing
/// there, and its text field throws. A part with a width [ofItsOwn], as a
/// placeholder has, is read there too: `in a Row: throws "BoxConstraints forces
/// an infinite width."`.
///
/// Where the part stands for several [lines] of text, the last is to be 60 %
/// as wide as the first, as a paragraph's: `its last line is 65 % as wide as
/// its first, not 60 %`.
///
/// It reads layout boxes and the drawn pixels.
///
/// ```dart
/// final check = DesignFillWidthCheck(
///   label: 'a placeholder',
///   host: (child) => NotesApp(sheet: child),
///   part: () => const NotesPlaceholder(),
///   ofItsOwn: true,
/// );
/// expect(await check.check(tester), hasNoDesignProblems);
/// ```
@immutable
class DesignFillWidthCheck {
  /// A check of [part] in the app [host] makes.
  const DesignFillWidthCheck({
    this.label = '',
    required this.host,
    required this.part,
    this.ofItsOwn = false,
    this.lines = 1,
  }) : assert(lines > 0);

  /// What the check's messages call what it checks: the design system, the
  /// screen or the part.
  final String label;

  /// Makes the app round the page the check lays out, so that [part] finds the
  /// design system's theme.
  final Widget Function(Widget child) host;

  /// Makes the part, with no width given.
  final Widget Function() part;

  /// Whether the part has a width of its own where its parent gives none.
  final bool ofItsOwn;

  /// How many lines of text the part stands for.
  final int lines;

  static const _room = 360.0;
  static const _beside = 40.0;
  static const _ground = Color(0xFF7F7F7F);
  static const _lastLine = 0.6;

  /// Lays the part out in each place and gives what it found.
  Future<DesignReport> check(WidgetTester tester) async {
    final found = <String>[];
    final report = FlutterError.onError;
    for (final (place, room, make) in _places()) {
      final said = <String>[];
      FlutterError.onError = (details) =>
          said.add('throws "${_firstLineOf(details)}"');
      final picture = GlobalKey();
      final box = GlobalKey();
      try {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          host(
            Align(
              alignment: Alignment.topLeft,
              child: RepaintBoundary(
                key: picture,
                child: ColoredBox(
                  color: _ground,
                  child: SizedBox(
                    width: _room,
                    height: _room,
                    child: make(KeyedSubtree(key: box, child: part())),
                  ),
                ),
              ),
            ),
          ),
        );
        await _settle(tester, 8);
        if (said.isEmpty) {
          final wide = tester.getSize(find.byKey(box)).width;
          final drawn = await _drawnLines(tester, picture);
          if (room != null && wide < room - 0.5) {
            said.add('${_px(wide)} wide where there is room for ${_px(room)}');
          } else if (drawn.isEmpty) {
            said.add('draws nothing');
          } else if (lines > 1) {
            final last = drawn.last / drawn.first;
            if (drawn.length < 2 || (last - _lastLine).abs() > 0.03) {
              found.add(
                'its last line is ${(last * 100).round()} % as wide as its '
                'first, not ${(_lastLine * 100).round()} %',
              );
              break;
            }
          }
        }
      } finally {
        FlutterError.onError = report;
      }
      if (said.isEmpty) continue;
      found.add('in $place: ${said.first}');
      // What threw may have left the tree broken for the next.
      if (said.first.startsWith('throws')) break;
    }
    return DesignReport(label, found);
  }

  // Each place's name, the width it has for the part (null where it says
  // none), and how it holds it.
  List<(String, double?, Widget Function(Widget part))> _places() => [
    (
      'a Column from its start',
      _room,
      (part) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [part],
      ),
    ),
    (
      'a Column that stretches it',
      _room,
      (part) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [part],
      ),
    ),
    ('a ListView', _room, (part) => ListView(children: [part])),
    (
      'an Expanded',
      _room - _beside,
      (part) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: _beside),
          Expanded(child: part),
        ],
      ),
    ),
    if (ofItsOwn)
      (
        'a Row',
        null,
        (part) =>
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [part]),
      ),
  ];

  // How wide each line drawn on [picture]'s plain ground is, from the top.
  static Future<List<double>> _drawnLines(
    WidgetTester tester,
    GlobalKey picture,
  ) async {
    final boundary =
        picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final pixels = await DrawnPixels.read(boundary, 1, tester.runAsync);
    final DrawnPixels(:width, :height) = pixels;
    final colors = pixels.bytes.buffer.asUint32List();
    // Its last pixel: no part reaches down to it.
    final ground = colors.last;
    final lines = <double>[];
    var from = width;
    var to = 0;
    for (var y = 0; y < height; y++) {
      var empty = true;
      for (var x = 0; x < width; x++) {
        if (colors[y * width + x] == ground) continue;
        empty = false;
        from = math.min(from, x);
        to = math.max(to, x + 1);
      }
      if (empty && to > 0) {
        lines.add((to - from).toDouble());
        from = width;
        to = 0;
      }
    }
    return lines;
  }

  static String _firstLineOf(FlutterErrorDetails details) =>
      details.exceptionAsString().trim().split('\n').first;
}
