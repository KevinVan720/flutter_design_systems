import 'package:stint_studio/stint_studio.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintStudio(launch: launch, repository: repository),
  );
}
