// A toast is as wide as its words and its action need.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => NeumorphicApp(home: home),
    show: (context, message, action) => showNeumorphicSnackBar(
      context,
      message: message,
      actionLabel: action,
      onAction: () {},
    ),
  );
}
