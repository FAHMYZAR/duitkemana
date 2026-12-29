import 'package:flutter_test/flutter_test.dart';
import 'package:duitkemana/main.dart';

void main() {
  testWidgets('layar login tampil saat belum ada token', (tester) async {
    await tester.pumpWidget(const DuitKemanaApp(hasToken: false));
    await tester.pump();
    expect(find.text('Duit Kemana?'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
