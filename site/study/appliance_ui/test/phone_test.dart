import 'package:stint_appliance/stint_appliance.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintAppliance(launch: launch, repository: repository),
  );
}
