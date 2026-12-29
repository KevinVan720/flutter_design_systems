import 'package:lacquer_ui/lacquer_ui.dart' show lacquerLoadFonts;
import 'package:stint_lacquer/stint_lacquer.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    loadFonts: lacquerLoadFonts,
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintLacquer(launch: launch, repository: repository),
  );
}
