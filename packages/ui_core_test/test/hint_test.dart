// testHint on fields drawn as plainly as they can be: one that is as tall as its
// hint passes, and so does one that cuts it at the lines it shows.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/hint.dart';

Widget _app(Widget home) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  pageRouteBuilder: <T>(settings, builder) =>
      PageRouteBuilder<T>(pageBuilder: (context, _, _) => builder(context)),
  home: DefaultTextStyle(
    style: const TextStyle(fontSize: 16, height: 1.5),
    child: home,
  ),
);

void main() {
  testHint(
    app: _app,
    field: (hint, minLines, maxLines) => RawTextField(
      hintText: hint,
      minLines: minLines,
      maxLines: maxLines,
      builder: (context, field) =>
          RawTextFieldHint(field: field, hint: Text(field.hintText!)),
    ),
  );

  testHint(
    app: _app,
    field: (hint, minLines, maxLines) => RawTextField(
      hintText: hint,
      minLines: minLines,
      maxLines: maxLines,
      builder: (context, field) => RawTextFieldHint(
        field: field,
        hint: Text(
          field.hintText!,
          maxLines: minLines ?? maxLines ?? 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ),
  );
}
