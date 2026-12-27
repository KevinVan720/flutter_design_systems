import 'package:keycap_ui/keycap_ui.dart';
import 'package:stint_keycap/stint_keycap.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintKeycap(launch: launch, repository: repository),
  loadFonts: keycapLoadFonts,
);
