import 'dart:async';

import 'package:kuralvi_ui/kuralvi_ui.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  KuralviTypography.disableRuntimeFetching();
  await testMain();
}
