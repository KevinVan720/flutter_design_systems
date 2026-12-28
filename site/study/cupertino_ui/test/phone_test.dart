import 'package:stint_cupertino/stint_cupertino.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintCupertino(launch: launch, repository: repository),
  );
}
