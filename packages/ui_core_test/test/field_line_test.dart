// testFieldLine on a field drawn here, in Roboto.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/field_line.dart';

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

void main() {
  testFieldLine(
    loadFonts: _roboto,
    app: (child) => WidgetsApp(
      color: const Color(0xFFFFFFFF),
      builder: (context, _) =>
          ColoredBox(color: const Color(0xFFFFFFFF), child: child),
    ),
    fields: {
      'text field': (words, mark) => _Field(words, mark, maxLines: 1),
      'words alone': (words, _) => _Field(words, null, maxLines: 1),
    },
    messageFields: {
      'message field': (words, mark) => _Field(words, mark, maxLines: 6),
    },
  );
}

class _Field extends StatefulWidget {
  const _Field(this.words, this.mark, {required this.maxLines});

  final TextEditingController words;
  final Widget? mark;
  final int maxLines;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = RawControlBox.grownHeight(context, 40, _style);
    return DecoratedBox(
      decoration: BoxDecoration(border: Border.all()),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: RawCapCenter(
              child: RawTextEntryBox(
                minHeight: height,
                maxLines: widget.maxLines,
                controller: widget.words,
                child: EditableText(
                  controller: widget.words,
                  focusNode: _focus,
                  minLines: 1,
                  maxLines: widget.maxLines,
                  style: _style,
                  cursorColor: const Color(0xFF101010),
                  backgroundCursorColor: const Color(0xFF808080),
                ),
              ),
            ),
          ),
          if (widget.mark case final mark?)
            SizedBox(
              height: height,
              child: Center(child: mark),
            ),
        ],
      ),
    );
  }
}
