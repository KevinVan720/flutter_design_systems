import 'package:stint_neumorphism/stint_neumorphism.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintNeumorphism(launch: launch, repository: repository),
  );
}
