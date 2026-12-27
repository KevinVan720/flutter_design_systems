import 'package:stint_cyberdeck/stint_cyberdeck.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintCyberdeck(launch: launch, repository: repository),
  );
}
