import 'package:stint_one_design/stint_one_design.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintOneDesign(launch: launch, repository: repository),
  );
}
