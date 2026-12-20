import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/models.dart';

class AppMeta {
  const AppMeta(this.label, this.icon);
  final String label;
  final Uint8List? icon;
}

/// Everything that talks to Android (Kotlin). All calls degrade gracefully on
/// platforms where the native side does not exist (iOS, web, desktop, tests).
class NativeBridge {
  static const _usage = MethodChannel('mindshift/usage');
  static const _overlay = MethodChannel('mindshift/overlay');

  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<T?> _call<T>(MethodChannel ch, String m, [Object? args]) async {
    if (!supported) return null;
    try {
      return await ch.invokeMethod<T>(m, args);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e) {
      debugPrint('native $m failed: ${e.message}');
      return null;
    }
  }

  // ----------------------------------------------------------------- usage
  Future<bool> hasUsageAccess() async =>
      await _call<bool>(_usage, 'hasUsageAccess') ?? false;

  Future<void> openUsageSettings() => _call(_usage, 'openUsageSettings');

  Future<List<DayUsage>> queryRange(
    DateTime from,
    int days,
    int lateCutoffMin,
  ) async {
    final raw = await _call<List<Object?>>(_usage, 'queryRange', {
      'fromMs': from.millisecondsSinceEpoch,
      'days': days,
      'lateCutoffMin': lateCutoffMin,
    });
    if (raw == null) return [];
    final out = <DayUsage>[];
    for (final e in raw) {
      final m = Map<Object?, Object?>.from(e as Map);
      if (m['hasData'] != true) continue;
      final apps = <String, AppDay>{};
      for (final a in (m['apps'] as List)) {
        final am = Map<Object?, Object?>.from(a as Map);
        final pkg = am['pkg'] as String;
        apps[pkg] = AppDay(
          pkg: pkg,
          ms: (am['ms'] as num).toInt(),
          launches: (am['launches'] as num).toInt(),
          lateMs: (am['lateMs'] as num).toInt(),
        );
      }
      out.add(
        DayUsage(
          date: m['date'] as String,
          apps: apps,
          unlocks: (m['unlocks'] as num).toInt(),
          hourly: [for (final h in (m['hourly'] as List)) (h as num).toInt()],
        ),
      );
    }
    return out;
  }

  Future<List<({String pkg, String label})>> listApps() async {
    final raw = await _call<List<Object?>>(_usage, 'listApps');
    if (raw == null) return [];
    return [
      for (final e in raw)
        (pkg: (e as Map)['pkg'] as String, label: e['label'] as String),
    ];
  }

  Future<Map<String, AppMeta>> appInfo(
    List<String> pkgs, {
    int size = 96,
  }) async {
    if (pkgs.isEmpty) return {};
    final raw = await _call<Map<Object?, Object?>>(_usage, 'appInfo', {
      'packages': pkgs,
      'size': size,
    });
    if (raw == null) return {};
    final out = <String, AppMeta>{};
    raw.forEach((k, v) {
      final m = Map<Object?, Object?>.from(v as Map);
      out[k as String] = AppMeta(m['label'] as String, m['icon'] as Uint8List?);
    });
    return out;
  }

  Future<bool> isAccessibilityEnabled() async =>
      await _call<bool>(_usage, 'isAccessibilityEnabled') ?? false;

  Future<void> openAccessibilitySettings() =>
      _call(_usage, 'openAccessibilitySettings');

  /// Tells the scroll counter which apps to watch (the user's flagged apps).
  Future<void> setTrackedPackages(Iterable<String> pkgs) =>
      _call(_usage, 'setTrackedPackages', {'packages': pkgs.toList()});

  /// {package: swipes} counted on this phone for [day] (yyyy-MM-dd).
  Future<Map<String, int>> scrollCounts(String day) async {
    final s = await _call<String>(_usage, 'scrollCounts', {'day': day});
    if (s == null) return {};
    final m = jsonDecode(s) as Map<String, dynamic>;
    return m.map((k, v) => MapEntry(k, (v as num).toInt()));
  }

  // --------------------------------------------------------------- overlay
  void listenOverlayStopped(VoidCallback onStopped) {
    if (!supported) return;
    _overlay.setMethodCallHandler((call) async {
      if (call.method == 'overlayStopped') onStopped();
    });
  }

  Future<bool> canDrawOverlays() async =>
      await _call<bool>(_overlay, 'canDrawOverlays') ?? false;

  Future<void> requestOverlayPermission() =>
      _call(_overlay, 'requestOverlayPermission');

  Future<void> startOverlay() => _call(_overlay, 'startOverlay');
  Future<void> stopOverlay() => _call(_overlay, 'stopOverlay');
  Future<bool> overlayRunning() async =>
      await _call<bool>(_overlay, 'isRunning') ?? false;

  Future<void> updateOverlay(Map<String, Object?> payload) =>
      _call(_overlay, 'updateOverlay', {'payload': jsonEncode(payload)});
}
