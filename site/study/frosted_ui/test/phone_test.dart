import 'package:stint_frosted/stint_frosted.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintFrosted(launch: launch, repository: repository),
  );
}
