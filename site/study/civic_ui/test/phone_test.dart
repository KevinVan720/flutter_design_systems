import 'package:stint_civic/stint_civic.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintCivic(launch: launch, repository: repository),
  );
}
