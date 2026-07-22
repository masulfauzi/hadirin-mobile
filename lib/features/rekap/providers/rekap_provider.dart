import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hadirin_mobile/features/rekap/data/rekap_repository.dart';
import 'package:hadirin_mobile/features/rekap/models/rekap_item_model.dart';

final rekapRepositoryProvider = Provider<RekapRepository>(
  (ref) => RekapRepository(),
);

class SelectedRekapMonth extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void goToPreviousMonth() {
    state = DateTime(state.year, state.month - 1);
  }

  void goToNextMonth() {
    state = DateTime(state.year, state.month + 1);
  }
}

final selectedRekapMonthProvider =
    NotifierProvider<SelectedRekapMonth, DateTime>(SelectedRekapMonth.new);

final rekapListProvider = FutureProvider.autoDispose<List<RekapItemModel>>((
  ref,
) {
  final month = ref.watch(selectedRekapMonthProvider);
  return ref.watch(rekapRepositoryProvider).getRekap(month);
});
