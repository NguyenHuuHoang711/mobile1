# Flutter StaticScreen Refactoring - Implementation Guide

## Project Structure Overview

The refactored project follows a clean architecture pattern with clear separation of concerns:

```
lib/features/staticScreen/
├── models/                    # Data models with fromJson/toJson
│   ├── user_model.dart
│   ├── guide_model.dart
│   ├── tour_model.dart
│   ├── trip_model.dart
│   ├── news_model.dart
│   ├── message_model.dart
│   ├── conversation_model.dart
│   ├── notification_model.dart
│   ├── auth_response_model.dart
│   └── index.dart            # Export all models
│
├── services/                  # API services (Dio-based)
│   ├── api_client.dart       # Base API client with interceptors
│   ├── auth_service.dart
│   ├── user_service.dart
│   ├── guide_service.dart
│   ├── tour_service.dart
│   ├── trip_service.dart
│   ├── news_service.dart
│   ├── conversation_service.dart
│   ├── notification_service.dart
│   ├── search_service.dart
│   └── index.dart            # Export all services
│
├── providers/                 # Provider-based state management
│   ├── auth_provider.dart    # Authentication state
│   ├── guide_provider.dart
│   ├── tour_provider.dart
│   ├── trip_provider.dart
│   ├── news_provider.dart
│   └── index.dart
│
├── widgets/                   # Reusable UI components
│   └── (to be populated with extracted widgets)
│
├── screens/                   # Main screen files (to be refactored)
│   ├── explore.dart
│   ├── sign_in.dart
│   ├── profile.dart
│   └── ... (other screens)
│
├── core/                      # Shared utilities
│   ├── constants.dart
│   ├── widgets.dart
│   └── doc.md
```

## Completed Components

### 1. Data Models (models/)

All models include:

- `fromJson()` constructor for deserializing API responses
- `toJson()` method for serializing to JSON
- Proper type handling with null safety
- Inheritance relationships (e.g., Guide contains User)

**Models Created:**

- `User` - Base user data structure
- `Guide` - Guide profile with pricing and ratings
- `Tour` - Tour offerings with provider info
- `Trip` - User-defined trips with owner/guide details
- `News` - News articles with tags and author
- `Message` - Conversation messages
- `Conversation` - Chat conversations with members
- `Notification` - System notifications
- `AuthResponse` - Authentication response wrapper

### 2. API Services (services/)

All services use the centralized `ApiClient` with:

- Automatic JWT token attachment
- Token refresh logic for 401 responses
- Structured error handling
- Full CRUD operations where applicable

**Services Created:**

- `AuthService` - signup, signin, logout, password reset
- `UserService` - profile management, user search
- `GuideService` - guide listing and details
- `TourService` - tour browsing and booking
- `TripService` - trip CRUD operations
- `NewsService` - news fetching
- `ConversationService` - messaging operations
- `NotificationService` - notification management
- `SearchService` - unified search across resources

### 3. API Client (services/api_client.dart)

Features:

- Base URL configuration (localhost:5000/api/v1)
- Dio HTTP client setup
- JWT token management via SharedPreferences
- Automatic token refresh on 401 status
- Request/Response interceptors
- Error handling

### 4. State Management (providers/)

Each provider manages:

- Data loading state
- Error messages
- CRUD operations with state updates
- Lazy loading patterns

**Providers Created:**

- `AuthProvider` - manages authentication state and user session
- `GuideProvider` - guides data and selection
- `TourProvider` - tours data and bookings
- `TripProvider` - trips management with CRUD
- `NewsProvider` - news articles fetching

## Setup Instructions

### 1. Install Dependencies

```bash
flutter pub get
```

The pubspec.yaml has been updated with:

- `provider: ^6.0.0` - State management
- `dio: ^5.4.0` - HTTP client

### 2. Initialize Services in main.dart

```dart
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'lib/features/staticScreen/services/index.dart';
import 'lib/features/staticScreen/providers/index.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  final apiClient = ApiClient(prefs);
  final authService = AuthService(apiClient);
  final userService = UserService(apiClient);
  // ... initialize other services

  final authProvider = await AuthProvider.create(authService, userService);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
        ChangeNotifierProvider(create: (_) => GuideProvider(GuideService(apiClient))),
        ChangeNotifierProvider(create: (_) => TourProvider(TourService(apiClient))),
        ChangeNotifierProvider(create: (_) => TripProvider(TripService(apiClient))),
        ChangeNotifierProvider(create: (_) => NewsProvider(NewsService(apiClient))),
      ],
      child: const MyApp(),
    ),
  );
}
```

### 3. Configure API Base URL

In `services/api_client.dart`, update the `baseUrl`:

```dart
static const String baseUrl = 'http://your-api-url/api/v1';
```

## API Integration Mapping

### Authentication Flow

- Sign Up: `POST /auth/signup`
- Sign In: `POST /auth/signin`
- Refresh: `POST /auth/refresh`
- Logout: `POST /auth/logout`

### User Management

- Get Current User: `GET /users/me`
- Update Profile: `PATCH /users/me`
- Get User by ID: `GET /users/:id`
- Search Users: `GET /users`

### Guides

- List Guides: `GET /guides`
- Get Guide Details: `GET /guides/:id`
- Choose Guide: `POST /guides/:id/choose`

### Tours

- List Tours: `GET /tours`
- Get Tour Details: `GET /tours/:id`
- Book Tour: `POST /tours/:id/book`

### Trips

- Create Trip: `POST /trips`
- List Trips: `GET /trips`
- Get Trip Details: `GET /trips/:id`
- Update Trip: `PATCH /trips/:id`
- Mark Finished: `POST /trips/:id/mark_finished`

### Messaging & Conversations

- Create Conversation: `POST /conversations`
- List Conversations: `GET /conversations`
- Get Messages: `GET /conversations/:id/messages`
- Send Message: `POST /conversations/:id/messages`

### Notifications

- Get Notifications: `GET /notifications`
- Mark as Read: `POST /notifications/mark_read`

### News

- List News: `GET /news`
- Get News Details: `GET /news/:id`

### Search

- Unified Search: `GET /search?q=query&type=guide|tour|news`

## Next Steps - Screen Refactoring

### Phase 1: Auth Screens

Refactor: `sign_in.dart`, `sign_up.dart`, `forgot_password.dart`, `check_email.dart`, `change_password.dart`

**Changes:**

1. Replace hardcoded validation with `AuthProvider.signIn()`
2. Add error display from `AuthProvider.error`
3. Replace navigation on success with state-based routing

### Phase 2: Discovery Screens

Refactor: `explore.dart`, `guide_detail.dart`, `tour_detail.dart`, `search_screen.dart`

**Changes:**

1. Add `ChangeNotifierProvider` listeners for data loading
2. Replace hardcoded data with dynamic content from providers
3. Add loading and error states

### Phase 3: User Profile Screens

Refactor: `profile.dart`, `edit_profile.dart`, `settings.dart`

**Changes:**

1. Fetch user data from `AuthProvider.currentUser`
2. Implement profile update with `UserService`
3. Add edit/save functionality with state updates

### Phase 4: Trip Management

Refactor: `my_trips.dart`, `create_new_trip.dart`, `trip_detail.dart`

**Changes:**

1. Use `TripProvider` for trip listing and creation
2. Replace form validation with proper submission
3. Add real-time trip updates

### Phase 5: Communication Screens

Refactor: `chat.dart`, `chat_detail.dart`, `notification.dart`, `add_friend.dart`

**Changes:**

1. Add `ConversationService` for messaging
2. Implement WebSocket for real-time messages
3. Add notification listener from `NotificationService`

### Phase 6: Reusable Widgets

Extract and place in `widgets/` folder:

- `ItemCard` - Generic item card component
- `CustomHeader` - Header sections
- `TourCard` - Tour display card
- `GuideCard` - Guide profile card
- `TripsCard` - Trip list item
- `NewsCard` - News article card

## UI Preservation

**Important:** All original UI/UX elements are preserved:

- Colors, typography, spacing remain unchanged
- Layout and constraints are maintained
- Only data source changes from hardcoded → API
- No visual modifications unless explicitly requested

## Error Handling Strategy

Each service includes:

1. Try-catch with `DioException` handling
2. API error response parsing
3. User-friendly error messages in providers
4. Network error detection

Usage in screens:

```dart
if (provider.error != null) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(provider.error!)),
  );
}
```

## Token Management

Tokens are automatically:

1. Stored in SharedPreferences after login
2. Attached to every API request via interceptor
3. Refreshed automatically on 401 response
4. Cleared on logout

## Future Enhancements

1. **WebSocket Integration**: For real-time messages and notifications
2. **Pagination**: Implement efficient list pagination
3. **Offline Support**: Add local caching with Hive/SQLite
4. **Image Upload**: Extend `MediaService` for media uploads
5. **Test Coverage**: Add unit tests for services and providers
6. **Analytics**: Track user interactions and API calls
