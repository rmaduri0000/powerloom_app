import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:powerloom_app/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  testWidgets('Powerloom app opens home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const PowerloomApp());
    expect(find.text('POWERLOOM'), findsOneWidget);
  });
}
