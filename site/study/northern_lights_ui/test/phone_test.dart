import 'package:stint_northern_lights/stint_northern_lights.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintNorthernLights(launch: launch, repository: repository),
  );
}
