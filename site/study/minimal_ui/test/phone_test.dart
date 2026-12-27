import 'package:stint_minimal/stint_minimal.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintMinimal(launch: launch, repository: repository),
  );
}
