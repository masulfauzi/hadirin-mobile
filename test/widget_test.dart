import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hadirin_mobile/main.dart';

void main() {
  testWidgets('HadirinApp menampilkan splash screen di awal', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: HadirinApp()));
    await tester.pump();

    expect(find.text('Hadir.in'), findsOneWidget);
    expect(find.text('Presensi Mudah, Kerja Produktif'), findsOneWidget);
  });
}
