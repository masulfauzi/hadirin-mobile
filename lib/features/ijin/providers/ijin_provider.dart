import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hadirin_mobile/features/ijin/data/ijin_repository.dart';
import 'package:hadirin_mobile/features/ijin/models/ijin_model.dart';

final ijinRepositoryProvider = Provider<IjinRepository>(
  (ref) => IjinRepository(),
);

final ijinListProvider = FutureProvider.autoDispose<List<IjinModel>>((ref) {
  return ref.watch(ijinRepositoryProvider).getIjinList();
});
