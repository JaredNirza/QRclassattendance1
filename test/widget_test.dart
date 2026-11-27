import 'package:flutter_test/flutter_test.dart';
import 'package:my_project/main.dart';

void main() {
  testWidgets('ServiceCatalog app renders catalog list and opens item details',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ServiceCatalogApp());
    await tester.pumpAndSettle();

    expect(find.text('ServiceCatalog'), findsOneWidget);
    expect(find.text('Student Smart ID Replacement'), findsOneWidget);
    expect(find.text('View Details'), findsWidgets);

    await tester.tap(find.text('View Details').first);
    await tester.pumpAndSettle();

    expect(find.text('Service Details'), findsOneWidget);
    expect(find.text('SRV-101'), findsWidgets);
  });
}
