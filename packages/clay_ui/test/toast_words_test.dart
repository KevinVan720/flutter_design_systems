// A toast is as wide as its words and its action need.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => ClayApp(home: home),
    show: (context, message, action) =>
        showClayToast(context, message, actionLabel: action, onAction: () {}),
  );
}
