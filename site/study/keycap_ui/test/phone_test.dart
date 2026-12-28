import 'package:stint_keycap/stint_keycap.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintKeycap(launch: launch, repository: repository),
  );
}
