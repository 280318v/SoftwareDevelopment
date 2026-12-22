import 'package:densapo/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Health page is displayed', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('でんサポ 開発環境確認'), findsOneWidget);
    expect(find.text('接続確認'), findsOneWidget);
    expect(find.text('未確認'), findsOneWidget);
  });
}
