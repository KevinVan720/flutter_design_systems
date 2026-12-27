import 'package:stint_hyper/stint_hyper.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintHyper(launch: launch, repository: repository),
  );
}
