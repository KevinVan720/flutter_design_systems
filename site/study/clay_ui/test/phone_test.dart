import 'package:stint_clay/stint_clay.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintClay(launch: launch, repository: repository),
  );
}
