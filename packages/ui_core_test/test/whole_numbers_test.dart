// testWholeNumbers on fields drawn here, in Roboto: one as wide as its digits with room for the text cursor beside them,
// and one that fills its row.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core_test/whole_numbers.dart';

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
  testWholeNumbers(
    loadFonts: _roboto,
    app: (child) => WidgetsApp(
      color: const Color(0xFFFFFFFF),
      builder: (context, _) => Overlay.wrap(child: child),
    ),
    fields: {
      'as wide as its digits': (value, max) => _Field(value, max: max),
      'as wide as its row': (value, _) => _Field(value),
    },
  );
}

class _Field extends StatefulWidget {
  const _Field(this.value, {this.max});

  final double value;

  /// The largest number, whose width the field has; null to fill the row.
  final double? max;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  late final _text = TextEditingController(
    text: widget.value.toStringAsFixed(0),
  );
  final _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final input = EditableText(
      controller: _text,
      focusNode: _focus,
      style: _style,
      textAlign: TextAlign.center,
      cursorColor: _style.color!,
      backgroundCursorColor: _style.color!,
    );
    return switch (widget.max) {
      null => input,
      final max => Stack(
        clipBehavior: Clip.none,
        children: [
          Visibility.maintain(
            visible: false,
            child: Text(max.toStringAsFixed(0), style: _style),
          ),
          // The text cursor's 2 pixels and the one that EditableText adds.
          Positioned.fill(right: -3, child: input),
        ],
      ),
    };
  }
}
