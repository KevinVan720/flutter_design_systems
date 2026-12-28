import 'package:stint_ant_design/fonts.dart';
import 'package:stint_ant_design/stint_ant_design.dart';

import '../../stint_core/test/support/pages.dart';

void main() {
  const shadow =
      "a main button's hard shadow is counted; the button is 32 as the others";
  checkPages(
    app: (launch, repository) =>
        StintAntDesign(launch: launch, repository: repository),
    loadFonts: loadAntDesignSiteFonts,
    sizesUnless: const {
      '" is 34 high beside "': shadow,
      '" of 34': shadow,
      '") and 34 ("': shadow,
      'marks have their middle at 1024 (':
          "an empty box's thin line is read as a sign, its middle is the ticked"
          " box's",
    },
  );
}
