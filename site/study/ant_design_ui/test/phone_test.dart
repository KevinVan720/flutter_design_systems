import 'package:stint_ant_design/stint_ant_design.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintAntDesign(launch: launch, repository: repository),
  );
}
