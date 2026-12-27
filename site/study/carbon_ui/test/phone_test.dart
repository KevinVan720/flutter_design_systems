import 'package:stint_carbon/stint_carbon.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintCarbon(launch: launch, repository: repository),
  );
}
