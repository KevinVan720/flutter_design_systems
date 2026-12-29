import 'package:backlit_ui/backlit_ui.dart' show backlitLoadFonts;
import 'package:stint_backlit/stint_backlit.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    loadFonts: backlitLoadFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintBacklit(launch: launch, repository: repository),
  );
}
