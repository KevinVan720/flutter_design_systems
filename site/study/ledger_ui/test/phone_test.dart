import 'package:stint_ledger/stint_ledger.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintLedger(launch: launch, repository: repository),
  );
}
