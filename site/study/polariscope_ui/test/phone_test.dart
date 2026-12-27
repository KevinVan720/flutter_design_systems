import 'package:stint_polariscope/stint_polariscope.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintPolariscope(launch: launch, repository: repository),
  );
}
