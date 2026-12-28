import 'package:stint_polariscope/stint_polariscope.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintPolariscope(launch: launch, repository: repository),
  );
}
