import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hadirin_mobile/features/presensi/data/presensi_repository.dart';

final presensiRepositoryProvider = Provider<PresensiRepository>(
  (ref) => PresensiRepository(),
);
