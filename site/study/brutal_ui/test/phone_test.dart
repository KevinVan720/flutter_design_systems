import 'package:stint_brutal/stint_brutal.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintBrutal(launch: launch, repository: repository),
  );
}
