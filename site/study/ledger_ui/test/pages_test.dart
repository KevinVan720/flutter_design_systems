import 'package:ledger_ui/ledger_ui.dart' show ledgerLoadFonts;
import 'package:stint_ledger/stint_ledger.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintLedger(launch: launch, repository: repository),
  loadFonts: ledgerLoadFonts,
);
