import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationCoords {
  const LocationCoords({
    required this.latitude,
    required this.longitude,
    this.accuracyMeters,
  });

  final double latitude;
  final double longitude;

  /// Radius, in metres, the fix is likely within, as reported by the OS. The
  /// backend credits it toward the store's geofence (capped), so staff indoors
  /// with a drifting fix aren't turned away. Null when unknown.
  final double? accuracyMeters;
}

abstract class LocationServiceBase {
  Future<LocationCoords?> getCurrentCoords();
}

class LocationService implements LocationServiceBase {
  const LocationService();

  /// Purpose key in Info.plist's `NSLocationTemporaryUsageDescriptionDictionary`
  /// shown when asking an iOS user with Precise Location off for a precise fix.
  static const String _preciseAccuracyPurposeKey = 'AttendanceCheckIn';

  /// A fix at least this sharp ends sampling early.
  static const double _goodEnoughAccuracyMeters = 20;

  /// How long to keep sampling for a sharper fix. Indoors the first fixes are
  /// often coarse (Wi-Fi/cell) and tighten as GPS settles.
  static const Duration _sampleWindow = Duration(seconds: 8);

  /// Fixes older than this are the OS's cached location, not where the
  /// employee is now; used only if nothing fresher arrives.
  static const Duration _maxFixAge = Duration(seconds: 30);

  @override
  Future<LocationCoords?> getCurrentCoords() async {
    if (!await Geolocator.isLocationServiceEnabled()) return null;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      debugPrint('Location permission denied: $permission');
      return null;
    }

    await _ensurePreciseAccuracy();

    try {
      final position = await _sampleBestFix() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.best,
              timeLimit: Duration(seconds: 5),
            ),
          );
      debugPrint('Location fix accuracy: ${position.accuracy}m');
      return LocationCoords(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyMeters: position.accuracy > 0 ? position.accuracy : null,
      );
    } catch (e) {
      debugPrint('Failed to get location: $e');
      return null;
    }
  }

  /// With iOS Precise Location off, every fix is blurred by several hundred
  /// metres and can never pass a store's geofence; ask for a precise fix for
  /// this check-in instead.
  Future<void> _ensurePreciseAccuracy() async {
    try {
      final status = await Geolocator.getLocationAccuracy();
      if (status == LocationAccuracyStatus.reduced) {
        await Geolocator.requestTemporaryFullAccuracy(
          purposeKey: _preciseAccuracyPurposeKey,
        );
      }
    } catch (e) {
      debugPrint('Could not check location accuracy: $e');
    }
  }

  /// Listens to location updates for up to [_sampleWindow] and returns the
  /// sharpest fresh fix, stopping early once one is [_goodEnoughAccuracyMeters]
  /// or better. Null when no fix arrived at all.
  Future<Position?> _sampleBestFix() async {
    Position? bestFresh;
    Position? bestStale;
    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    final subscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 0,
      ),
    ).listen(
      (position) {
        final fresh =
            DateTime.now().difference(position.timestamp).abs() <= _maxFixAge;
        if (fresh) {
          if (bestFresh == null || position.accuracy < bestFresh!.accuracy) {
            bestFresh = position;
          }
          if (position.accuracy > 0 &&
              position.accuracy <= _goodEnoughAccuracyMeters) {
            finish();
          }
        } else if (bestStale == null ||
            position.accuracy < bestStale!.accuracy) {
          bestStale = position;
        }
      },
      onError: (Object e) {
        debugPrint('Location stream error: $e');
        finish();
      },
      onDone: finish,
    );

    await done.future.timeout(_sampleWindow, onTimeout: () {});
    await subscription.cancel();
    return bestFresh ?? bestStale;
  }
}
