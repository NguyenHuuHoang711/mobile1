import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fellow4u/features/staticScreen/models/guide_model.dart';
import 'package:fellow4u/features/staticScreen/models/news_model.dart';
import 'package:fellow4u/features/staticScreen/models/tour_model.dart';
import 'package:fellow4u/features/staticScreen/models/user_model.dart';
import 'package:fellow4u/features/staticScreen/providers/guide_provider.dart';
import 'package:fellow4u/features/staticScreen/providers/news_provider.dart';
import 'package:fellow4u/features/staticScreen/providers/tour_provider.dart';
import 'package:fellow4u/features/staticScreen/screens/explore.dart';
import 'package:fellow4u/features/staticScreen/services/api_client.dart';
import 'package:fellow4u/features/staticScreen/screens/guide_detail.dart';
import 'package:fellow4u/features/staticScreen/screens/news_detail.dart';
import 'package:fellow4u/features/staticScreen/screens/search_screen.dart';
import 'package:fellow4u/features/staticScreen/screens/tour_detail.dart';
import 'package:fellow4u/features/staticScreen/services/guide_service.dart';
import 'package:fellow4u/features/staticScreen/services/news_service.dart';
import 'package:fellow4u/features/staticScreen/services/tour_service.dart';

class FakeGuideService extends GuideService {
  FakeGuideService(ApiClient apiClient) : super(apiClient);

  final Guide sampleGuide = Guide(
    userId: 'guide-1',
    languages: ['Vietnamese', 'English'],
    pricingRules: {'base': 10},
    ratingAvg: 4.8,
    reviewCount: 120,
    videoUrl: null,
    description: 'Local guide offering custom tours in Danang.',
    pricePerHour: 25.0,
    location: 'Danang, Vietnam',
    user: User(
      id: 'guide-1',
      email: 'test.guide@example.com',
      firstName: 'Test',
      lastName: 'Guide',
      role: 'guide',
      country: 'Vietnam',
      phone: '0123456789',
      avatarUrl: 'https://example.com/guide-avatar.png',
      bio: 'Experienced local guide.',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  );

  @override
  Future<List<Guide>> getGuides({
    String? location,
    double? minRating,
    int page = 1,
    int limit = 10,
  }) async {
    return [sampleGuide];
  }

  @override
  Future<Guide> getGuideById(String guideId) async {
    return sampleGuide;
  }

  @override
  Future<void> chooseGuide(String guideId) async {
    return;
  }
}

class FakeTourService extends TourService {
  FakeTourService(ApiClient apiClient) : super(apiClient);

  final Tour sampleTour = Tour(
    id: 'tour-1',
    title: 'Da Nang - Ba Na - Hoi An',
    providerId: 'guide-1',
    description: 'A beautiful day tour from Danang to Hoi An.',
    price: '400.00',
    duration: '3 days',
    tags: ['city', 'culture'],
    images: ['https://example.com/tour-image.png'],
    featured: true,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
    provider: User(
      id: 'guide-1',
      email: 'test.guide@example.com',
      firstName: 'Test',
      lastName: 'Guide',
      role: 'guide',
      country: 'Vietnam',
      phone: '0123456789',
      avatarUrl: 'https://example.com/guide-avatar.png',
      bio: 'Experienced local guide.',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  );

  @override
  Future<List<Tour>> getTours({
    bool? featured,
    String? q,
    int page = 1,
    int limit = 10,
  }) async {
    return [sampleTour];
  }

  @override
  Future<Tour> getTourById(String tourId) async {
    return sampleTour;
  }

  @override
  Future<Map<String, dynamic>> bookTour(String tourId) async {
    return {'success': true};
  }
}

class FakeNewsService extends NewsService {
  FakeNewsService(ApiClient apiClient) : super(apiClient);

  final News sampleNews = News(
    id: 'news-1',
    title: 'New Destination in Danang City',
    body: 'A full article about the new destination in Danang.',
    excerpt: 'New destination in Danang City',
    authorId: 'guide-1',
    datePublished: DateTime.now(),
    tags: ['travel', 'news'],
    imageUrl: 'https://example.com/news-image.png',
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
    author: User(
      id: 'guide-1',
      email: 'test.guide@example.com',
      firstName: 'Test',
      lastName: 'Guide',
      role: 'guide',
      country: 'Vietnam',
      phone: '0123456789',
      avatarUrl: 'https://example.com/guide-avatar.png',
      bio: 'Experienced local guide.',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  );

  @override
  Future<List<News>> getNews({
    int page = 1,
    int limit = 10,
    String? tag,
  }) async {
    return [sampleNews];
  }

  @override
  Future<News> getNewsById(String newsId) async {
    return sampleNews;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GuideProvider guideProvider;
  late TourProvider tourProvider;
  late NewsProvider newsProvider;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
  });

  Future<Widget> buildTestApp() async {
    final prefs = await SharedPreferences.getInstance();
    final guideService = FakeGuideService(ApiClient(prefs));
    final tourService = FakeTourService(ApiClient(prefs));
    final newsService = FakeNewsService(ApiClient(prefs));

    return MultiProvider(
      providers: [
        Provider<GuideService>(create: (_) => guideService),
        Provider<TourService>(create: (_) => tourService),
        Provider<NewsService>(create: (_) => newsService),
        ChangeNotifierProvider<GuideProvider>(
          create: (context) {
            guideProvider = GuideProvider(context.read<GuideService>());
            return guideProvider;
          },
        ),
        ChangeNotifierProvider<TourProvider>(
          create: (context) {
            tourProvider = TourProvider(context.read<TourService>());
            return tourProvider;
          },
        ),
        ChangeNotifierProvider<NewsProvider>(
          create: (context) {
            newsProvider = NewsProvider(context.read<NewsService>());
            return newsProvider;
          },
        ),
      ],
      child: const MaterialApp(home: ExploreScreen()),
    );
  }

  Future<Widget> buildGuideDetailApp() async {
    final prefs = await SharedPreferences.getInstance();
    final guideService = FakeGuideService(ApiClient(prefs));

    return MultiProvider(
      providers: [
        Provider<GuideService>(create: (_) => guideService),
        ChangeNotifierProvider<GuideProvider>(
          create: (context) => GuideProvider(context.read<GuideService>()),
        ),
      ],
      child: const MaterialApp(home: GuideDetailScreen(guideId: 'guide-1')),
    );
  }

  Future<Widget> buildSearchApp() async {
    return const MaterialApp(home: SearchScreen());
  }

  Future<Widget> buildTourDetailApp() async {
    return const MaterialApp(
      home: TourDetailScreen(
        title: 'Da Nang - Ba Na - Hoi An',
        price: '\$400.00',
        imgUrl: 'https://example.com/tour-image.png',
      ),
    );
  }

  Future<Widget> buildNewsDetailApp() async {
    return const MaterialApp(
      home: NewsDetailScreen(
        title: 'New Destination in Danang City',
        date: '2026-05-05',
        imgUrl: 'https://example.com/news-image.png',
      ),
    );
  }

  testWidgets('ExploreScreen loads API data and navigates to guide detail', (
    WidgetTester tester,
  ) async {
    final app = await buildTestApp();

    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Best Guides'), findsOneWidget);
      expect(find.text('Featured Tours'), findsOneWidget);

      expect(find.text('Test Guide'), findsWidgets);
      expect(find.text('Danang, Vietnam'), findsWidgets);
      expect(find.text('Da Nang - Ba Na - Hoi An'), findsOneWidget);

      final listFinder = find.byWidgetPredicate(
        (widget) =>
            widget is ListView && widget.scrollDirection == Axis.vertical,
      );
      await tester.drag(listFinder, const Offset(0, -600));
      await tester.pumpAndSettle();

      expect(find.text('Travel News'), findsOneWidget);
      expect(find.text('New Destination in Danang City'), findsOneWidget);

      final guideCard = find.text('Test Guide').first;
      await tester.tap(guideCard);
      await tester.pumpAndSettle();

      expect(find.text('Test Guide'), findsOneWidget);
      expect(find.text('Danang, Vietnam'), findsWidgets);
    });
  });

  testWidgets('GuideDetailScreen loads selected guide from provider', (
    WidgetTester tester,
  ) async {
    final app = await buildGuideDetailApp();

    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(app);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('Test Guide'), findsOneWidget);
      expect(find.text('120 Reviews'), findsOneWidget);
      expect(find.text('Danang, Vietnam'), findsWidgets);
      expect(
        find.text('Local guide offering custom tours in Danang.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('SearchScreen performs query and navigates to guide detail', (
    WidgetTester tester,
  ) async {
    final app = await buildSearchApp();

    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('Popular destinations'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Danang');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.text('Guides in Danang'), findsOneWidget);
      expect(find.text('Tours in Danang'), findsOneWidget);

      final guideCard = find.text('Tuan Tran').first;
      await tester.tap(guideCard);
      await tester.pumpAndSettle();

      expect(find.text('Tuan Tran'), findsOneWidget);
      expect(find.text('Danang, Vietnam'), findsWidgets);
    });
  });

  testWidgets('TourDetailScreen displays passed title and price', (
    WidgetTester tester,
  ) async {
    final app = await buildTourDetailApp();

    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('Da Nang - Ba Na - Hoi An'), findsWidgets);
      expect(find.text('\$400.00'), findsWidgets);
      expect(find.text('BOOK THIS TOUR'), findsOneWidget);
    });
  });

  testWidgets('NewsDetailScreen displays passed title and date', (
    WidgetTester tester,
  ) async {
    final app = await buildNewsDetailApp();

    await mockNetworkImagesFor(() async {
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      expect(find.text('New Destination in Danang City'), findsOneWidget);
      expect(find.text('2026-05-05'), findsOneWidget);
      expect(find.byIcon(Icons.calendar_today), findsOneWidget);
    });
  });
}
