// testFigures on parts that write their figures as plainly as they can: in
// words, on a canvas, for a screen reader, and only under a mouse.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/figures.dart';

String _share(BuildContext context) =>
    RawWidgetsLocalizations.of(context).formatPercent(.4);

class _Scale extends CustomPainter {
  _Scale(this.words);

  final RawWidgetsLocalizations words;

  @override
  void paint(Canvas canvas, Size size) {
    for (final at in const [0, 50, 100]) {
      final text = TextPainter(
        text: TextSpan(text: words.formatDecimal(at)),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset(size.width * at / 100, 0));
      text.dispose();
    }
  }

  @override
  bool shouldRepaint(_Scale old) => false;
}

void main() {
  testFigures(
    app: (child, {required brightness, required locale}) => WidgetsApp(
      color: const Color(0xFF000000),
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      localizationsDelegates: RawWidgetsLocalizations.delegates,
      builder: (context, _) => child,
    ),
    parts: {
      'words': () => Builder(builder: (context) => Text(_share(context))),
      'a scale on a canvas': () => Builder(
        builder: (context) => CustomPaint(
          size: const Size(200, 20),
          painter: _Scale(RawWidgetsLocalizations.of(context)),
        ),
      ),
      'a value only said': () => Builder(
        builder: (context) => Semantics(
          label: 'Done',
          value: _share(context),
          child: const SizedBox.square(dimension: 40),
        ),
      ),
      'a figure beside a progress bar': () => RawProgress(
        value: .4,
        semanticLabel: 'Upload',
        builder: (context, details) => Text(_share(context)),
      ),
      'a figure under a mouse': () {
        var hovered = false;
        return StatefulBuilder(
          builder: (context, setState) => MouseRegion(
            onEnter: (_) => setState(() => hovered = true),
            onExit: (_) => setState(() => hovered = false),
            child: SizedBox(
              width: 100,
              height: 40,
              child: Text(hovered ? _share(context) : 'Share'),
            ),
          ),
        );
      },
      'a code typed in': () => RawOtpField(
        length: 4,
        slotBuilder: (context, slot) =>
            SizedBox.square(dimension: 40, child: Text(slot.character)),
      ),
      'a number typed in': () => RawNumberField(
        value: 12,
        onChanged: (_) {},
        fieldBuilder: (context, details) => SizedBox(
          width: 100,
          child: EditableText(
            controller: details.controller,
            focusNode: details.focusNode,
            keyboardType: details.keyboardType,
            inputFormatters: details.inputFormatters,
            style: const TextStyle(color: Color(0xFF000000)),
            cursorColor: const Color(0xFF000000),
            backgroundCursorColor: const Color(0xFF808080),
          ),
        ),
        buttonBuilder: (context, details) =>
            const SizedBox.square(dimension: 40),
        layoutBuilder: (context, field, decrement, increment) =>
            Row(children: [decrement, field, increment]),
      ),
      'a counter': () => RawCounter(
        value: 1284,
        transitionBuilder: (context, details, isUp, child) => child,
      ),
    },
  );
}
