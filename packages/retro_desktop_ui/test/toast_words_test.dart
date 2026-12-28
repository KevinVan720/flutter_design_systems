// A toast is as wide as its words and its action need.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => RetroDesktopApp(home: home),
    show: (context, message, action) => showRetroDesktopSnackBar(
      context,
      message,
      actionLabel: action,
      onAction: () {},
    ),
  );
}
