// A toast is as wide as its words and its action need.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => HologramApp(home: home),
    show: (context, message, action) => showHologramToast(
      context,
      Text(message),
      actionLabel: Text(action),
      onAction: () {},
    ),
  );
}
