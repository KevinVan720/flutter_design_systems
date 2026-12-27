import 'package:hyper_ui/hyper_ui.dart';
import 'package:stint_hyper/stint_hyper.dart';

import '../../stint_core/test/support/containers.dart';

/// Hyper's containers are its cards. None may stand on another; a field is a
/// control, not a container.
void main() => checkContainers(
  look: 'Hyper',
  app: (launch, repository) =>
      StintHyper(launch: launch, repository: repository),
  kind: (widget) =>
      widget is HyperCard || widget is HyperListGroup ? 'card' : null,
);
