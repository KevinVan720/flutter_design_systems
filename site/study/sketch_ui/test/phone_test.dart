import 'package:stint_sketch/stint_sketch.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintSketch(launch: launch, repository: repository),
  );
}
