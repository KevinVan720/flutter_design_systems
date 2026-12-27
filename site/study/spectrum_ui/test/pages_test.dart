import 'package:spectrum_ui/spectrum_ui.dart' show spectrumLoadFonts;
import 'package:stint_spectrum/stint_spectrum.dart';

import '../../stint_core/test/support/pages.dart';

void main() => checkPages(
  app: (launch, repository) =>
      StintSpectrum(launch: launch, repository: repository),
  loadFonts: spectrumLoadFonts,
);
