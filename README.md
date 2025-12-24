# Posts Flutter Demo App

A production-style Flutter demo app showcasing clean architecture with Cubit state management.

## Features

- ✅ Posts listing with pagination (10 per page)
- ✅ Search functionality with 500ms debounce
- ✅ Load More button (not infinite scroll)
- ✅ Loading, error (with retry), and empty states
- ✅ Image loading with placeholder/fallback
- ✅ Clean architecture with feature-based structure
- ✅ No API calls or JSON parsing in widgets

## Tech Stack

- **Flutter** (stable)
- **flutter_bloc** (Cubit for state management)
- **dio** (HTTP client)
- **equatable** (state equality)
- **cached_network_image** (image caching with placeholder)

## Project Structure

```
lib/
  core/
    config/app_config.dart          # Base URL and defaults
    network/dio_client.dart         # Dio instance + interceptors
    network/api_exception.dart      # Error mapping
    utils/debouncer.dart            # 500ms debouncer
  features/
    posts/
      models/post.dart              # Post model (fromJson/toJson)
      services/posts_api_service.dart  # API calls
      cubit/posts_state.dart        # State classes
      cubit/posts_cubit.dart        # Business logic
      ui/posts_page.dart            # Main page
      ui/widgets/                    # UI components
  main.dart                         # App entry point
```

## Setup Instructions

1. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

2. **Configure API Base URL:**
   - Open `lib/core/config/app_config.dart`
   - Update the `baseUrl` constant with your API base URL
   - Example: `'http://localhost:8000'` or `'https://api.example.com'`

3. **Run the app:**
   ```bash
   flutter run
   ```

## API Endpoint

The app expects the following API endpoint:

- **GET** `/api/posts`
  - Query parameters:
    - `page` (integer, default: 1)
    - `per_page` (integer, default: 10)
    - `search` (string, optional)

### Expected Response Format

```json
{
  "data": [
    {
      "id": 1,
      "title": "Sample Post Title",
      "description": "This is a sample post description.",
      "image": "https://example.com/image.jpg",
      "created_at": "2024-01-01T00:00:00.000000Z",
      "updated_at": "2024-01-01T00:00:00.000000Z"
    }
  ],
  "current_page": 1,
  "last_page": 5,
  "per_page": 10,
  "total": 42
}
```

## Architecture Overview

### Clean Architecture Principles

1. **Separation of Concerns:**
   - Models: Data structures
   - Services: API communication
   - Cubit: Business logic and state management
   - UI: Presentation only

2. **No Business Logic in UI:**
   - All API calls go through the service layer
   - Cubit handles all state transitions
   - Widgets only render state

3. **Feature-Based Structure:**
   - Each feature is self-contained
   - Easy to scale and maintain

### State Management Flow

1. **Initial Load:**
   - UI calls `cubit.load()`
   - Cubit emits `PostsLoading`
   - API service fetches page 1
   - Cubit emits `PostsSuccess` or `PostsError` or `PostsEmpty`

2. **Search:**
   - User types in search field
   - Debouncer waits 500ms
   - UI calls `cubit.search(query)`
   - Cubit resets to page 1 and fetches filtered results

3. **Load More:**
   - User taps "Load More" button
   - UI calls `cubit.loadMore()`
   - Cubit appends next page to existing list
   - Shows loading indicator while fetching

4. **Error Handling:**
   - Initial load errors: Show error view with retry button
   - Load more errors: Show snackbar (non-blocking)

## Notes for Juniors

- **Cubit vs Bloc:** This app uses Cubit (simpler) instead of Bloc. Cubit is easier to understand for beginners.
- **State Classes:** Each state represents a different UI state. The UI rebuilds when state changes.
- **Equatable:** Used to compare states efficiently. Prevents unnecessary rebuilds.
- **Debouncer:** Prevents making too many API calls while user is typing.
- **Error Handling:** Always handle errors gracefully. Show user-friendly messages.

## Troubleshooting

- **Connection errors:** Make sure your API server is running and the base URL is correct
- **CORS issues:** If testing with a web browser, ensure your API allows CORS from Flutter
- **Image loading issues:** Check that image URLs are valid and accessible

