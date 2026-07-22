import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hadirin_mobile/features/presensi/models/presensi_model.dart';
import 'package:hadirin_mobile/features/presensi/providers/presensi_provider.dart';

final presensiTodayProvider = FutureProvider.autoDispose<PresensiTodayModel>((
  ref,
) {
  return ref.watch(presensiRepositoryProvider).getToday();
});

/// Null berarti GPS tidak aktif / permission ditolak.
final locationStatusProvider = FutureProvider.autoDispose<Position?>((
  ref,
) async {
  final serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) return null;

  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    return null;
  }

  try {
    return await Geolocator.getCurrentPosition().timeout(
      const Duration(seconds: 10),
    );
  } catch (_) {
    return null;
  }
});

final currentTimeProvider = StreamProvider.autoDispose<DateTime>((ref) {
  return Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now());
});
