import 'package:stint_streamline/stint_streamline.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintStreamline(launch: launch, repository: repository),
  );
}
