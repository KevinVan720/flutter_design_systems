import 'package:stint_backlit/stint_backlit.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintBacklit(launch: launch, repository: repository),
  );
}
