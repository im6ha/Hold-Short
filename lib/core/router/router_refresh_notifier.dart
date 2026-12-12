import 'dart:async';

import 'package:flutter/foundation.dart';

/// Turns a stream (the AuthCubit's state changes) into a [Listenable] that
/// makes GoRouter re-run its redirect.
class RouterRefreshNotifier extends ChangeNotifier {
  RouterRefreshNotifier(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
