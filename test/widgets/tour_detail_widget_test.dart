import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:fellow4u/features/staticScreen/screens/tour_detail.dart';

void main() {
  testWidgets('TourDetailScreen renders and book button works', (
    WidgetTester tester,
  ) async {
    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: TourDetailScreen(
            title: 'Test Tour',
            price: '\$123.45',
            imgUrl: 'https://example.com/img.jpg',
          ),
        ),
      );

      // Wait for frames
      await tester.pumpAndSettle(Duration(seconds: 1));

      // Find specific widget (e.g., first occurrence or by type)
      expect(find.byType(Text), findsWidgets);
      expect(find.text('\$123.45'), findsOneWidget);
      expect(find.text('BOOK THIS TOUR'), findsOneWidget);

      // Tap book button
      await tester.tap(find.text('BOOK THIS TOUR'));
      await tester.pump();

      debugPrint('========== TEST REQUEST ==========');
      debugPrint('Mock network image loaded successfully');
      debugPrint('========== TEST RESPONSE ==========');
      debugPrint('TourDetailScreen rendered');
    });
  });
}
