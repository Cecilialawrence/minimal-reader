import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_reader/core/data/database.dart';
import 'package:minimal_reader/main.dart';

void main() {
  testWidgets('书库页能构建并显示空态', (tester) async {
    final db = AppDatabase.memory();
    await tester.pumpWidget(MinimalReaderApp(db: db));
    await tester.pumpAndSettle();

    expect(find.text('极简阅读器'), findsWidgets);
    expect(find.text('书库是空的'), findsOneWidget);
    await db.close();
  });
}