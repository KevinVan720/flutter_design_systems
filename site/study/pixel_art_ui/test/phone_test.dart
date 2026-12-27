import 'package:stint_pixel_art/stint_pixel_art.dart';

import '../../stint_core/test/support/phone.dart';

void main() {
  checkPhone(
    app: (launch, repository) =>
        StintPixelArt(launch: launch, repository: repository),
  );
}
