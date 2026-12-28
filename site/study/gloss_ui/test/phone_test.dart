import 'package:stint_gloss/stint_gloss.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintGloss(launch: launch, repository: repository),
  );
}
