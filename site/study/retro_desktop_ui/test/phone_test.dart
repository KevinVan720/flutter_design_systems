import 'package:stint_retro_desktop/stint_retro_desktop.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintRetroDesktop(launch: launch, repository: repository),
    loadFonts: retroDesktopLoadFonts,
  );
}
