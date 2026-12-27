import 'package:retro_desktop_ui/retro_desktop_ui.dart'
    show retroDesktopLoadFonts;
import 'package:stint_retro_desktop/stint_retro_desktop.dart';

import '../../stint_core/test/support/parts.dart';

void main() => checkParts(
  plainDots: true,
  loadFonts: retroDesktopLoadFonts,
  app: (launch, repository) =>
      StintRetroDesktop(launch: launch, repository: repository),
  // Retro Desktop has no hover card: a teammate's avatar names them in a
  // tooltip, and the Team tab says the rest.
  without: {Without.hoverCard},
);
