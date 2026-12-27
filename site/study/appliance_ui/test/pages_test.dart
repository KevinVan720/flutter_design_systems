import 'package:appliance_ui/appliance_ui.dart' show applianceLoadFonts;
import 'package:stint_appliance/stint_appliance.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintAppliance(launch: launch, repository: repository),
  loadFonts: applianceLoadFonts,
);
