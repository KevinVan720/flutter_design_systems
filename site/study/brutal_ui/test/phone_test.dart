import 'package:stint_brutal/stint_brutal.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintBrutal(launch: launch, repository: repository),
  );
}
