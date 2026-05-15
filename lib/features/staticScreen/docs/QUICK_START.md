# 🚀 Quick Start Guide - Flutter StaticScreen Refactoring

## ⏱️ 5-Minute Setup

### Step 1: Install Dependencies

```bash
cd /home/dell/code/ltdd/app/fellow4u
flutter pub get
```

### Step 2: Configure API URL

Edit `lib/features/staticScreen/services/api_client.dart`:

```dart
static const String baseUrl = 'http://localhost:5000/api/v1';  // Change to your server
```

### Step 3: Update main.dart

Copy the initialization from `lib/main_initialization_template.dart` into your `lib/main.dart`

### Step 4: Test the Setup

```bash
flutter run
```

---

## 📚 Quick Reference

### Using Providers in Screens

```dart
// Read provider data
final authProvider = context.read<AuthProvider>();

// Listen to provider changes
Consumer<AuthProvider>(
  builder: (context, provider, _) {
    return Column(
      children: [
        if (provider.isLoading)
          CircularProgressIndicator(),
        if (provider.error != null)
          Text('Error: ${provider.error}'),
        // Your UI here
      ],
    );
  },
)
```

### Common Provider Operations

```dart
// Auth
authProvider.signIn(email: 'user@example.com', password: 'pass')
authProvider.signUp(...)
authProvider.logout()

// Guides
guideProvider.fetchGuides()
guideProvider.fetchGuide(guideId)

// Tours
tourProvider.fetchTours()
tourProvider.bookTour(tourId)

// Trips
tripProvider.createTrip(...)
tripProvider.fetchTrips()

// News
newsProvider.fetchNews()
```

### API Response Handling

All providers have:

- `isLoading` - true during API call
- `error` - null or error message string
- Data properties (guides, tours, trips, etc.)

---

## 📁 Project Structure Reminder

```
lib/features/staticScreen/
├── models/         ← Data models (fromJson/toJson)
├── services/       ← API calls (Dio)
├── providers/      ← State management (ChangeNotifier)
├── widgets/        ← Reusable UI (extract here)
└── screens/        ← Main screens (refactor these)
```

---

## 🎯 Refactoring Checklist

### Phase 1: Auth Screens

- [ ] `sign_in.dart` → Use `AuthProvider.signIn()`
- [ ] `sign_up.dart` → Use `AuthProvider.signUp()`
- [ ] `forgot_password.dart` → Use `AuthProvider.forgotPassword()`

Pattern:

```dart
final success = await authProvider.signIn(email: ..., password: ...);
if (success) {
  Navigator.pushReplacement(context, ...);
} else {
  showSnackBar(authProvider.error);
}
```

### Phase 2: Discovery Screens

- [ ] `explore.dart` → Use `GuideProvider`, `TourProvider`, `NewsProvider`
- [ ] `guide_detail.dart` → Fetch from `GuideProvider`
- [ ] `tour_detail.dart` → Fetch from `TourProvider`

### Phase 3: User Screens

- [ ] `profile.dart` → Display `AuthProvider.currentUser`
- [ ] `edit_profile.dart` → Use `UserService`

### Phase 4: Trip Screens

- [ ] `my_trips.dart` → Use `TripProvider.fetchTrips()`
- [ ] `create_new_trip.dart` → Use `TripProvider.createTrip()`

### Phase 5: Communication

- [ ] `chat.dart` → Use `ConversationService`
- [ ] `notification.dart` → Use `NotificationService`

---

## 🔍 Key Files to Know

| File                              | Purpose                   |
| --------------------------------- | ------------------------- |
| `models/index.dart`               | Import all models         |
| `services/index.dart`             | Import all services       |
| `providers/index.dart`            | Import all providers      |
| `REFACTORING_GUIDE.md`            | Full implementation guide |
| `REFACTORED_SIGN_IN_EXAMPLE.dart` | Copy this pattern         |

---

## ⚠️ Common Mistakes to Avoid

❌ **Don't**: Hardcode API URLs in services
✅ **Do**: Use `api_client.dart` baseUrl

❌ **Don't**: Call services directly from screens
✅ **Do**: Use providers in screens

❌ **Don't**: Store tokens manually
✅ **Do**: Let `ApiClient` handle token storage

❌ **Don't**: Ignore loading state
✅ **Do**: Disable buttons during API calls

❌ **Don't**: Show raw API errors
✅ **Do**: Show user-friendly error messages

---

## 🧪 Testing Your Setup

1. **Auth Flow**

   ```dart
   // In any screen
   Consumer<AuthProvider>(
     builder: (context, auth, _) {
       return Text('Logged in: ${auth.isAuthenticated}');
     },
   )
   ```

2. **API Call**

   ```dart
   // In initState
   WidgetsBinding.instance.addPostFrameCallback((_) {
     context.read<GuideProvider>().fetchGuides();
   });
   ```

3. **Error Display**
   ```dart
   if (provider.error != null) {
     ScaffoldMessenger.of(context).showSnackBar(
       SnackBar(content: Text(provider.error!))
     );
   }
   ```

---

## 📱 Running the App

```bash
# Clean and run
flutter clean
flutter pub get
flutter run

# Run on specific device
flutter run -d chrome      # Web
flutter run -d emulator-5554  # Android emulator
```

---

## 🆘 Troubleshooting

**Issue**: "Type 'ApiClient' not found"

```
Solution: Ensure imports in main.dart:
import 'features/staticScreen/services/index.dart';
```

**Issue**: "No models used here"

```
Solution: Ensure you imported models:
import 'features/staticScreen/models/index.dart';
```

**Issue**: API returns 401

```
Solution: Token might be expired. ApiClient should refresh automatically.
If not, check token storage in SharedPreferences.
```

**Issue**: Loading state doesn't show

```
Solution: Wrap with Consumer widget:
Consumer<YourProvider>(builder: (context, provider, _) {...})
```

---

## 📞 Support Resources

- Full Guide: [REFACTORING_GUIDE.md](REFACTORING_GUIDE.md)
- API Docs: [API_DOCUMENTATION](api_documentation.md)
- Example Refactoring: [REFACTORED_SIGN_IN_EXAMPLE.dart](REFACTORED_SIGN_IN_EXAMPLE.dart)
- Files Inventory: [FILES_INVENTORY.md](FILES_INVENTORY.md)

---

**Ready to refactor?** Start with Phase 1 in [REFACTORING_GUIDE.md](REFACTORING_GUIDE.md)!

Last Updated: May 4, 2026
