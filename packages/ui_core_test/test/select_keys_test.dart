// testSelectKeys on a select drawn here, whose list a click opens at its value.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/select_keys.dart';

void main() {
  testSelectKeys(
    app: (home) => WidgetsApp(
      color: const Color(0xFFFFFFFF),
      textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: home,
    ),
    select: (options, value, onChanged) => RawSelect<String>(
      options: options,
      value: value,
      onChanged: onChanged,
      semanticLabel: 'Fruit',
      pointerOpenPlace: RawSelectOpenPlace.chosenNotHighlighted,
      fieldBuilder: (context, field) => RawButton(
        focusNode: field.focusNode,
        onPressed: field.toggle,
        semanticLabel: 'Fruit',
        builder: (context, states, _) =>
            SizedBox(height: 40, child: Text(field.label ?? 'Choose')),
      ),
      optionBuilder: (context, option, states) =>
          SizedBox(height: 36, child: Text(option)),
    ),
  );
}
