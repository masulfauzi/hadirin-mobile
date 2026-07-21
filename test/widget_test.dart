import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hadirin_mobile/main.dart';

void main() {
  testWidgets('HadirinApp menampilkan halaman demo widget', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: HadirinApp()));

    expect(find.text('Widget Demo'), findsOneWidget);
    expect(find.text('Presensi Hari Ini'), findsOneWidget);
  });
}
