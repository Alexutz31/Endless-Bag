import 'dart:async';

import 'package:flutter/widgets.dart';

/// Refreshes date-sensitive views on resume and at the next local midnight.
class LocalDayRefresh {
  LocalDayRefresh(this.onRefresh) {
    _listener = AppLifecycleListener(onResume: _refresh);
    _schedule();
  }

  final VoidCallback onRefresh;
  late final AppLifecycleListener _listener;
  Timer? _timer;

  void _schedule() {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _timer?.cancel();
    _timer = Timer(tomorrow.difference(now), _refresh);
  }

  void _refresh() {
    _schedule();
    onRefresh();
  }

  void dispose() {
    _timer?.cancel();
    _listener.dispose();
  }
}
