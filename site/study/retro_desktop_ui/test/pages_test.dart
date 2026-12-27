import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:stint_retro_desktop/stint_retro_desktop.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintRetroDesktop(launch: launch, repository: repository),
  loadFonts: retroDesktopLoadFonts,
);
