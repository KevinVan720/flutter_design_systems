// testCrumbGaps and testTypedGaps on a line of steps and fields drawn here, in Roboto.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/even_gaps.dart';

Future<void> _roboto() async {
  final root =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable)
          .parent
          .parent
          .parent
          .parent
          .parent
          .parent
          .path;
  final font = File(
    '$root/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
  ).readAsBytesSync();
  await (FontLoader(
    'Roboto',
  )..addFont(Future.value(ByteData.sublistView(font)))).load();
}

const _style = TextStyle(
  color: Color(0xFF101010),
  fontFamily: 'Roboto',
  fontSize: 16,
  height: 1.5,
);

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  builder: (context, _) => ColoredBox(
    color: const Color(0xFFFFFFFF),
    child: DefaultTextStyle(style: _style, child: child),
  ),
);

void main() {
  testCrumbGaps(
    loadFonts: _roboto,
    app: _app,
    breadcrumb: (words) => Builder(
      builder: (context) => RawTapTargetScope(
        targets: RawTapTargets.of(context).inLine,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, word) in words.indexed) ...[
              if (i > 0)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: SizedBox.square(
                    dimension: 4,
                    child: ColoredBox(color: Color(0xFF101010)),
                  ),
                ),
              RawButton(
                onPressed: () {},
                builder: (context, states, child) =>
                    RawTapTargetPadding(child: child!),
                child: RawCapCenter(child: Text(word)),
              ),
            ],
          ],
        ),
      ),
    ),
  );

  Widget segment(BuildContext context, RawDateSegmentDetails segment) =>
      RawTapTargetPadding(child: Text(segment.text));
  Widget frame(BuildContext context, Set<WidgetState> states, Widget parts) =>
      _Box(child: parts);
  testTypedGaps(
    loadFonts: _roboto,
    app: _app,
    textField: _Words.new,
    times: {
      'time field': (hour, minute) => RawTimeField(
        value: RawTimeOfDay(hour: hour, minute: minute),
        onChanged: (_) {},
        segmentBuilder: segment,
        frameBuilder: frame,
      ),
    },
    dates: {
      'date field': (day) => RawDateField(
        value: day,
        onChanged: (_) {},
        segmentBuilder: segment,
        frameBuilder: frame,
      ),
    },
  );
}

class _Box extends StatelessWidget {
  const _Box({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(border: Border.all()),
    child: SizedBox(
      height: 48,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 12),
        child: Align(alignment: AlignmentDirectional.centerStart, child: child),
      ),
    ),
  );
}

class _Words extends StatefulWidget {
  const _Words(this.words);

  final TextEditingController words;

  @override
  State<_Words> createState() => _WordsState();
}

class _WordsState extends State<_Words> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Box(
    child: EditableText(
      controller: widget.words,
      focusNode: _focus,
      style: _style,
      cursorColor: const Color(0xFF101010),
      backgroundCursorColor: const Color(0xFF101010),
    ),
  );
}
