// A toast is as wide as its words and its action need.
import 'package:backlit_ui/backlit_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => BacklitApp(home: home),
    show: (context, message, action) => showBacklitToast(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
  );
}
