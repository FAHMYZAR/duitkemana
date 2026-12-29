import 'package:flutter_test/flutter_test.dart';
import 'package:duitkemana/main.dart';

void main() {
  testWidgets('splash lalu login saat belum ada token', (tester) async {
    await tester.pumpWidget(const DuitKemanaApp(hasToken: false));
    await tester.pump();
    expect(find.text('Duit Kemana'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pump();
    expect(find.text('Duit Kemana?'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
