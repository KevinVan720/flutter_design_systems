import 'package:stint_nothing/stint_nothing.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintNothing(launch: launch, repository: repository),
  );
}
