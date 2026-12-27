import 'package:stint_hyper_design/stint_hyper_design.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintHyperDesign(launch: launch, repository: repository),
  );
}
