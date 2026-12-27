import 'package:stint_hologram/stint_hologram.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintHologram(launch: launch, repository: repository),
  );
}
