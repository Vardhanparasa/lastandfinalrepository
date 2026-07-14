import 'package:charge_kavach/main.dart';
import 'package:charge_kavach/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('builds the Charge Kavach home screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await StorageService.create();

    await tester.pumpWidget(ChargeKavachApp(storage: storage));
    await tester.pump();

    expect(find.text('Open Dashboard'), findsOneWidget);
  });
}
