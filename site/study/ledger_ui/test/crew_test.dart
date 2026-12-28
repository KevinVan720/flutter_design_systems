import 'package:ledger_ui/ledger_ui.dart' show ledgerLoadFonts;
import 'package:stint_ledger/stint_ledger.dart';

import '../../stint_core/test/support/crew.dart';

void main() => checkCrew(
  app: (launch, repository) =>
      StintLedger(launch: launch, repository: repository),
  loadFonts: ledgerLoadFonts,
);
