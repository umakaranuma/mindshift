import 'package:flutter/foundation.dart';

import '../services/native_bridge.dart';

/// Caches real app labels + icons read from the phone (PackageManager).
class AppMetaStore extends ChangeNotifier {
  AppMetaStore(this._native);
  final NativeBridge _native;

  final Map<String, AppMeta> _meta = {};
  final Set<String> _requested = {};
  final Set<String> _pending = {};
  bool _scheduled = false;

  AppMeta? of(String pkg) => _meta[pkg];

  /// Queue a package for lookup. Batched so lists of icons cost one native call.
  void request(String pkg) {
    if (!_native.supported || _requested.contains(pkg)) return;
    _requested.add(pkg);
    _pending.add(pkg);
    if (_scheduled) return;
    _scheduled = true;
    Future.delayed(const Duration(milliseconds: 40), _flush);
  }

  Future<void> _flush() async {
    _scheduled = false;
    final batch = _pending.toList();
    _pending.clear();
    final res = await _native.appInfo(batch);
    if (res.isEmpty) return;
    _meta.addAll(res);
    notifyListeners();
  }
}
