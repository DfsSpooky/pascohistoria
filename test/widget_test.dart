import 'package:flutter_test/flutter_test.dart';
import 'package:pascohistoria/core/di/service_locator.dart';
import 'package:pascohistoria/main.dart';

void main() {
  setUpAll(() {
    // Initialize dependency injection for the test environment
    ServiceLocator.init();
  });

  testWidgets('Dashboard loads and displays items after mock fetch', (WidgetTester tester) async {
    // Build our app and trigger a frame
    await tester.pumpWidget(const PascoHistoriaApp());

    // Allow mock data source asynchronous delays to resolve
    await tester.pumpAndSettle();

    // Verify that the Dashboard header and items are rendered correctly
    expect(find.text('DESCUBRE CERRO DE PASCO'), findsOneWidget);
    expect(find.text('La Chonguinada Pasqueña'), findsNWidgets(2));
  });
}
