import 'package:stint_lacquer/stint_lacquer.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    talk: 'chat',
    keepsChanges: true,
    app: (launch, repository) =>
        StintLacquer(launch: launch, repository: repository),
  );
}
