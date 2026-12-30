part of '../checks.dart';

/// Finds a widget that should fill the width it gets, such as a divider or a
/// progress bar, but is too narrow or draws nothing in some layouts.
///
/// It shows [part] in a [Column], in one that stretches its children, in a
/// [ListView] and in an [Expanded], and with [ofItsOwn] in a [Row]. If it
/// stands for several [lines] of text, the last must be 60 % as wide as the
/// first.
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
  /// Creates the check.
  const DesignFillWidthCheck({
    this.label = '',
    required this.host,
    required this.part,
    this.ofItsOwn = false,
    this.lines = 1,
  }) : assert(lines > 0);

  /// The name of what is checked, for the messages.
  final String label;

  /// Builds the app round `child`, with the design system's theme.
  final Widget Function(Widget child) host;

  /// Builds the widget to check, without a width.
  final Widget Function() part;

  /// Whether the widget has a width of its own in a [Row], as a placeholder for
  /// text has.
  final bool ofItsOwn;

  /// How many lines of text the widget stands for.
  final int lines;

  static const _room = 360.0;
  static const _beside = 40.0;
  static const _ground = Color(0xFF7F7F7F);
  static const _lastLine = 0.6;

  /// Shows the widget in each layout and checks it. It stops at the first
  /// layout in which the widget throws.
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
