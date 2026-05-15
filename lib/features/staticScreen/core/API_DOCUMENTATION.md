# API Documentation - UDA-Node-Server-Fellow4U

This document provides a comprehensive overview of the RESTful API and WebSocket events for the Fellow4U backend application.

---

## Table of Contents

1.  [General Information](#1-general-information)
    *   [Base URL](#base-url)
    *   [Authentication](#authentication)
    *   [Error Handling](#error-handling)
2.  [Authentication Endpoints (`/api/v1/auth`)](#2-authentication-endpoints-apiv1auth)
3.  [User & Profile Endpoints (`/api/v1/users`)](#3-user--profile-endpoints-apiv1users)
4.  [Guide & Discovery Endpoints (`/api/v1/guides`)](#4-guide--discovery-endpoints-apiv1guides)
5.  [Tour Endpoints (`/api/v1/tours`)](#5-tour-endpoints-apiv1tours)
6.  [Trip Endpoints (`/api/v1/trips`)](#6-trip-endpoints-apiv1trips)
7.  [Booking & Offer Endpoints (`/api/v1/bookings`)](#7-booking--offer-endpoints-apiv1bookings)
8.  [Friendship Endpoints (`/api/v1/friends`)](#8-friendship-endpoints-apiv1friends)
9.  [Conversation & Message Endpoints (`/api/v1/conversations`)](#9-conversation--message-endpoints-apiv1conversations)
10. [Notification Endpoints (`/api/v1/notifications`)](#10-notification-endpoints-apiv1notifications)
11. [Media Endpoints (`/api/v1/media`)](#11-media-endpoints-apiv1media)
12. [News/Article Endpoints (`/api/v1/news`)](#12-newsarticle-endpoints-apiv1news)
13. [Search Endpoints (`/api/v1/search`)](#13-search-endpoints-apiv1search)
14. [WebSocket Events](#14-websocket-events)

---

## 1. General Information

### Base URL
All API endpoints are prefixed with `/api/v1`.
Example: `http://localhost:5000/api/v1/auth/signup`

### Authentication
The API uses JSON Web Tokens (JWT) for authentication.
*   **Access Token**: Short-lived (15 minutes), sent in the `Authorization` header as `Bearer <access_token>`.
*   **Refresh Token**: Long-lived (7 days), used to obtain a new access token.

**How to authenticate:**
1.  Call `POST /api/v1/auth/signin` to get `access_token` and `refresh_token`.
2.  Include the `access_token` in the `Authorization` header for all protected routes.
    `Authorization: Bearer <your_access_token>`
3.  When the `access_token` expires, use `POST /api/v1/auth/refresh` with your `refresh_token` to get a new `access_token`.

### Error Handling
Errors are returned in a JSON object with an `error` field and an appropriate HTTP status code.

**Example Error Response:**
```json
{
  "error": "Invalid email or password"
}
```

---

## 2. Authentication Endpoints (`/api/v1/auth`)

### `POST /api/v1/auth/signup`
Registers a new user.

*   **Auth Required**: No
*   **Request Body**:
    ```json
    {
      "email": "user@example.com",
      "password": "StrongPassword123",
      "first_name": "John",
      "last_name": "Doe",
      "role": "traveler", // Optional: 'traveler', 'guide', 'admin' (default: 'traveler')
      "country": "Vietnam",
      "phone": "0901234567"
    }
    ```
*   **Success Response (201 Created)**:
    ```json
    {
      "message": "Sign up successful",
      "user": {
        "id": "uuid-of-user",
        "email": "user@example.com",
        "first_name": "John",
        "last_name": "Doe",
        "role": "traveler",
        "country": "Vietnam",
        "phone": "0901234567",
        "created_at": "2023-10-27T10:00:00.000Z",
        "updated_at": "2023-10-27T10:00:00.000Z"
      },
      "access_token": "jwt-access-token",
      "refresh_token": "jwt-refresh-token"
    }
    ```
*   **Error Response (400 Bad Request)**:
    ```json
    { "error": "Missing required fields: email, password" }
    ```
    ```json
    { "error": "Email already registered" }
    ```

### `POST /api/v1/auth/signin`
Authenticates a user and returns JWT tokens.

*   **Auth Required**: No
*   **Request Body**:
    ```json
    {
      "email": "user@example.com",
      "password": "StrongPassword123"
    }
    ```
*   **Success Response (200 OK)**:
    ```json
    {
      "message": "Sign in successful",
      "user": {
        "id": "uuid-of-user",
        "email": "user@example.com",
        "first_name": "John",
        "last_name": "Doe",
        "role": "traveler",
        "country": "Vietnam",
        "phone": "0901234567",
        "created_at": "2023-10-27T10:00:00.000Z",
        "updated_at": "2023-10-27T10:00:00.000Z"
      },
      "access_token": "jwt-access-token",
      "refresh_token": "jwt-refresh-token"
    }
    ```
*   **Error Response (401 Unauthorized)**:
    ```json
    { "error": "Invalid email or password" }
    ```

### `POST /api/v1/auth/refresh`
Obtains a new access token using a valid refresh token.

*   **Auth Required**: No
*   **Request Body**:
    ```json
    {
      "refresh_token": "jwt-refresh-token"
    }
    ```
*   **Success Response (200 OK)**:
    ```json
    {
      "access_token": "new-jwt-access-token"
    }
    ```
*   **Error Response (401 Unauthorized)**:
    ```json
    { "error": "Invalid or expired refresh token" }
    ```

### `POST /api/v1/auth/logout`
Invalidates the provided refresh token, effectively logging the user out.

*   **Auth Required**: No (but typically called by an authenticated client)
*   **Request Body**:
    ```json
    {
      "refresh_token": "jwt-refresh-token-to-invalidate"
    }
    ```
*   **Success Response (200 OK)**:
    ```json
    { "message": "Sign out successful" }
    ```

### `POST /api/v1/auth/forgot-password`
Initiates the password reset process (mock implementation).

*   **Auth Required**: No
*   **Request Body**:
    ```json
    {
      "email": "user@example.com"
    }
    ```
*   **Success Response (200 OK)**:
    ```json
    { "message": "If the email exists, a reset link has been sent." }
    ```

### `POST /api/v1/auth/reset-password`
Resets the user's password using a reset token (mock implementation).

*   **Auth Required**: No
*   **Request Body**:
    ```json
    {
      "token": "reset-token-from-email",
      "new_password": "NewStrongPassword123"
    }
    ```
*   **Success Response (200 OK)**:
    ```json
    { "message": "Password reset successfully (mock)" }
    ```

---

## 3. User & Profile Endpoints (`/api/v1/users`)

### `GET /api/v1/users/me`
Retrieves the profile of the currently authenticated user.

*   **Auth Required**: Yes (Any role)
*   **Success Response (200 OK)**:
    ```json
    {
      "data": {
        "id": "uuid-of-user",
        "email": "user@example.com",
        "first_name": "John",
        "last_name": "Doe",
        "role": "traveler",
        "country": "Vietnam",
        "phone": "0901234567",
        "avatar_url": null,
        "bio": null,
        "created_at": "2023-10-27T10:00:00.000Z",
        "updated_at": "2023-10-27T10:00:00.000Z"
        // If role is 'guide', guide_profile will be included
      }
    }
    ```

### `PATCH /api/v1/users/me`
Updates the profile of the currently authenticated user.

*   **Auth Required**: Yes (Any role)
*   **Request Body**:
    ```json
    {
      "first_name": "Jane",
      "bio": "Experienced traveler looking for new adventures.",
      "avatar_url": "http://example.com/new_avatar.jpg"
    }
    ```
*   **Success Response (200 OK)**:
    ```json
    {
      "data": {
        "id": "uuid-of-user",
        "email": "user@example.com",
        "first_name": "Jane",
        "last_name": "Doe",
        "role": "traveler",
        "country": "Vietnam",
        "phone": "0901234567",
        "avatar_url": "http://example.com/new_avatar.jpg",
        "bio": "Experienced traveler looking for new adventures.",
        "created_at": "2023-10-27T10:00:00.000Z",
        "updated_at": "2023-10-27T10:00:00.000Z"
      }
    }
    ```

### `GET /api/v1/users/:id`
Retrieves the public profile of a user by ID.

*   **Auth Required**: No
*   **Path Parameters**:
    *   `id`: UUID of the user.
*   **Success Response (200 OK)**:
    ```json
    {
      "data": {
        "id": "uuid-of-user",
        "email": "user@example.com",
        "first_name": "John",
        "last_name": "Doe",
        "role": "traveler",
        "country": "Vietnam",
        "phone": "0901234567",
        "avatar_url": null,
        "bio": null,
        "created_at": "2023-10-27T10:00:00.000Z",
        "updated_at": "2023-10-27T10:00:00.000Z",
        "guide_profile": null // If user is not a guide
      }
    }
    ```
*   **Error Response (404 Not Found)**:
    ```json
    { "error": "User not found" }
    ```

### `GET /api/v1/users`
Searches for users based on a query string.

*   **Auth Required**: No
*   **Query Parameters**:
    *   `query`: (Optional) Search term for `first_name`, `last_name`, or `email`.
    *   `page`: (Optional) Page number (default: 1).
    *   `limit`: (Optional) Number of results per page (default: 10).
*   **Success Response (200 OK)**:
    ```json
    {
      "total": 1,
      "data": [
        {
          "id": "uuid-of-user",
          "email": "user@example.com",
          "first_name": "John",
          "last_name": "Doe",
          "role": "traveler",
          "country": "Vietnam",
          "phone": "0901234567",
          "avatar_url": null,
          "bio": null,
          "created_at": "2023-10-27T10:00:00.000Z",
          "updated_at": "2023-10-27T10:00:00.000Z"
        }
      ]
    }
    ```

---

## 4. Guide & Discovery Endpoints (`/api/v1/guides`)

### `GET /api/v1/guides`
Retrieves a list of guides, with optional filtering.

*   **Auth Required**: No
*   **Query Parameters**:
    *   `location`: (Optional) Filter by guide's location.
    *   `min_rating`: (Optional) Filter by minimum average rating.
    *   `page`: (Optional) Page number (default: 1).
    *   `limit`: (Optional) Number of results per page (default: 10).
*   **Success Response (200 OK)**:
    ```json
    {
      "total": 1,
      "data": [
        {
          "user_id": "uuid-of-guide-user",
          "languages": ["English", "Vietnamese"],
          "pricing_rules": { "half_day": 50, "full_day": 90 },
          "rating_avg": 4.8,
          "review_count": 15,
          "video_url": "http://example.com/guide_intro.mp4",
          "location": "Da Nang",
          "User": { // Associated User data
            "id": "uuid-of-guide-user",
            "first_name": "Guide",
            "last_name": "One",
            "avatar_url": "http://example.com/guide_avatar.jpg",
            "country": "Vietnam"
          }
        }
      ]
    }
    ```

### `GET /api/v1/guides/:id`
Retrieves details of a specific guide by user ID.

*   **Auth Required**: No
*   **Path Parameters**:
    *   `id`: UUID of the guide's user ID.
*   **Success Response (200 OK)**:
    ```json
    {
      "data": {
        "user_id": "uuid-of-guide-user",
        "languages": ["English", "Vietnamese"],
        "pricing_rules": { "half_day": 50, "full_day": 90 },
        "rating_avg": 4.8,
        "review_count": 15,
        "video_url": "http://example.com/guide_intro.mp4",
        "location": "Da Nang",
        "User": { // Associated User data
          "id": "uuid-of-guide-user",
          "email": "guide@example.com",
          "first_name": "Guide",
          "last_name": "One",
          "role": "guide",
          "country": "Vietnam",
          "phone": "0901234567",
          "avatar_url": "http://example.com/guide_avatar.jpg",
          "bio": "Experienced guide in Da Nang.",
          "created_at": "2023-10-27T10:00:00.000Z",
          "updated_at": "2023-10-27T10:00:00.000Z"
        }
      }
    }
    ```
*   **Error Response (404 Not Found)**:
    ```json
    { "error": "Guide not found" }
    ```

### `POST /api/v1/guides/:id/choose`
(Mocked) Placeholder for a traveler to initiate a booking/offer request with a guide.

*   **Auth Required**: Yes (Traveler role)
*   **Path Parameters**:
    *   `id`: UUID of the guide's user ID.
*   **Success Response (200 OK)**:
    ```json
    { "message": "Guide chosen successfully (mock)" }
    ```

---

## 5. Tour Endpoints (`/api/v1/tours`)

### `GET /api/v1/tours`
Retrieves a list of tours, with optional filtering.

*   **Auth Required**: No
*   **Query Parameters**:
    *   `featured`: (Optional) `true` to get only featured tours.
    *   `q`: (Optional) Search term for tour title.
    *   `page`: (Optional) Page number (default: 1).
    *   `limit`: (Optional) Number of results per page (default: 10).
*   **Success Response (200 OK)**:
    ```json
    {
      "total": 1,
      "data": [
        {
          "id": "uuid-of-tour",
          "title": "Da Nang City Tour",
          "provider_id": "uuid-of-provider-user",
          "description": "Explore the city of bridges",
          "price": "50.00",
          "duration": "4 hours",
          "tags": ["city", "culture"],
          "images": ["http://example.com/tour_img1.jpg"],
          "featured": true,
          "created_at": "2023-10-27T10:00:00.000Z",
          "updated_at": "2023-10-27T10:00:00.000Z",
          "provider": { // Associated User data
            "id": "uuid-of-provider-user",
            "first_name": "Tour",
            "last_name": "Provider",
            "avatar_url": null
          }
        }
      ]
    }
    ```

### `GET /api/v1/tours/:id`
Retrieves details of a specific tour by ID.

*   **Auth Required**: No
*   **Path Parameters**:
    *   `id`: UUID of the tour.
*   **Success Response (200 OK)**:
    ```json
    {
      "data": {
        "id": "uuid-of-tour",
        "title": "Da Nang City Tour",
        "provider_id": "uuid-of-provider-user",
        "description": "Explore the city of bridges",
        "price": "50.00",
        "duration": "4 hours",
        "tags": ["city", "culture"],
        "images": ["http://example.com/tour_img1.jpg"],
        "featured": true,
        "created_at": "2023-10-27T10:00:00.000Z",
        "updated_at": "2023-10-27T10:00:00.000Z",
        "provider": {
          "id": "uuid-of-provider-user",
          "first_name": "Tour",
          "last_name": "Provider",
          "avatar_url": null
        }
      }
    }
    ```
*   **Error Response (404 Not Found)**:
    ```json
    { "error": "Tour not found" }
    ```

### `POST /api/v1/tours/:id/book`
Books a specific tour. (Currently returns a success message, actual booking logic needs to be implemented based on schema).

*   **Auth Required**: Yes (Any role)
*   **Path Parameters**:
    *   `id`: UUID of the tour.
*   **Success Response (200 OK)**:
    ```json
    {
      "message": "Tour booked successfully",
      "data": {
        "tour_id": "uuid-of-tour",
        "user_id": "uuid-of-booking-user",
        "status": "paid",
        "amount": "50.00"
      }
    }
    ```

---

## 6. Trip Endpoints (`/api/v1/trips`)

### `POST /api/v1/trips`
Creates a new user-defined trip.

*   **Auth Required**: Yes (Any role)
*   **Request Body**:
    ```json
    {
      "title": "My Adventure to Hoi An",
      "location": "Hoi An, Vietnam",
      "date": "2024-12-25",
      "start_time": "09:00:00",
      "end_time": "17:00:00",
      "traveler_count": 2,
      "fee": 150.00,
      "language": "English",
      "attractions": ["Japanese Bridge", "Ancient Town"]
    }
    ```
*   **Success Response (201 Created)**:
    ```json
    {
      "data": {
        "id": "uuid-of-trip",
        "owner_id": "uuid-of-traveler",
        "title": "My Adventure to Hoi An",
        "location": "Hoi An, Vietnam",
        "date": "2024-12-25",
        "start_time": "09:00:00",
        "end_time": "17:00:00",
        "traveler_count": 2,
        "fee": "150.00",
        "language": "English",
        "attractions": ["Japanese Bridge", "Ancient Town"],
        "status": "open",
        "created_at": "2023-10-27T10:00:00.000Z",
        "updated_at": "2023-10-27T10:00:00.000Z"
      }
    }
    ```

### `GET /api/v1/trips`
Retrieves a list of trips, with optional filtering.

*   **Auth Required**: No
*   **Query Parameters**:
    *   `owner_id`: (Optional) Filter by the ID of the trip owner.
    *   `status`: (Optional) Filter by trip status (`draft`, `open`, `booked`, etc.).
    *   `page`: (Optional) Page number (default: 1).
    *   `limit`: (Optional) Number of results per page (default: 10).
*   **Success Response (200 OK)**:
    ```json
    {
      "total": 1,
      "data": [
        {
          "id": "uuid-of-trip",
          "owner_id": "uuid-of-traveler",
          "guide_id": null,
          "title": "My Adventure to Hoi An",
          "location": "Hoi An, Vietnam",
          "date": "2024-12-25",
          "start_time": "09:00:00",
          "end_time": "17:00:00",
          "traveler_count": 2,
          "fee": "150.00",
          "language": "English",
          "attractions": ["Japanese Bridge", "Ancient Town"],
          "status": "open",
          "created_at": "2023-10-27T10:00:00.000Z",
          "updated_at": "2023-10-27T10:00:00.000Z",
          "owner": { /* User object */ },
          "guide": null
        }
      ]
    }
    ```

### `GET /api/v1/trips/:id`
Retrieves details of a specific trip by ID.

*   **Auth Required**: No
*   **Path Parameters**:
    *   `id`: UUID of the trip.
*   **Success Response (200 OK)**:
    ```json
    {
      "data": {
        "id": "uuid-of-trip",
        "owner_id": "uuid-of-traveler",
        "guide_id": null,
        "title": "My Adventure to Hoi An",
        "location": "Hoi An, Vietnam",
        "date": "2024-12-25",
        "start_time": "09:00:00",
        "end_time": "17:00:00",
        "traveler_count": 2,
        "fee": "150.00",
        "language": "English",
        "attractions": ["Japanese Bridge", "Ancient Town"],
        "status": "open",
        "created_at": "2023-10-27T10:00:00.000Z",
        "updated_at": "2023-10-27T10:00:00.000Z",
        "owner": { /* User object */ },
        "guide": null
      }
    }
    ```
*   **Error Response (404 Not Found)**:
    ```json
    { "error": "Trip not found" }
    ```

### `PATCH /api/v1/trips/:id`
Updates details of a specific trip. Only the trip owner can update.

*   **Auth Required**: Yes (Trip owner)
*   **Path Parameters**:
    *   `id`: UUID of the trip.
*   **Request Body**:
    ```json
    {
      "title": "Updated Hoi An Adventure",
      "traveler_count": 3
    }
    ```
*   **Success Response (200 OK)**:
    ```json
    {
      "data": {
        "id": "uuid-of-trip",
        "title": "Updated Hoi An Adventure",
        // ... other updated fields
      }
    }
    ```
*   **Error Response (404 Not Found)**:
    ```json
    { "error": "Trip not found or unauthorized" }
    ```

### `POST /api/v1/trips/:id/offer`
A guide sends an offer to guide a specific trip.

*   **Auth Required**: Yes (Guide role)
*   **Path Parameters**:
    *   `id`: UUID of the trip.
*   **Request Body**:
    ```json
    {
      "price_offered": 120.00 // Optional, defaults to trip.fee if not provided
    }
    ```
*   **Success Response (201 Created)**:
    ```json
    {
      "message": "Offer sent successfully",
      "data": {
        "id": "uuid-of-booking-offer",
        "trip_id": "uuid-of-trip",
        "user_id": "uuid-of-guide",
        "role": "guide",
        "status": "pending",
        "price_offered": "120.00",
        "created_at": "2023-10-27T10:00:00.000Z"
      }
    }
    ```
*   **Error Response (403 Forbidden)**:
    ```json
    { "error": "Only guides can make offers" }
    ```
*   **Error Response (400 Bad Request)**:
    ```json
    { "error": "You have already made an offer for this trip" }
    ```

### `GET /api/v1/trips/:id/offers`
Retrieves all pending offers for a specific trip. Only the trip owner can view these.

*   **Auth Required**: Yes (Trip owner)
*   **Path Parameters**:
    *   `id`: UUID of the trip.
*   **Success Response (200 OK)**:
    ```json
    {
      "data": [
        {
          "id": "uuid-of-booking-offer",
          "trip_id": "uuid-of-trip",
          "user_id": "uuid-of-guide",
          "role": "guide",
          "status": "pending",
          "price_offered": "120.00",
          "created_at": "2023-10-27T10:00:00.000Z",
          "User": { /* Guide's User object */ }
        }
      ]
    }
    ```
*   **Error Response (403 Forbidden)**:
    ```json
    { "error": "Unauthorized to view these offers" }
    ```

### `POST /api/v1/trips/:id/offers/:offer_id/accept`
The trip owner accepts a specific offer from a guide. This will update the trip, the offer, and reject other pending offers. A new conversation is also created.

*   **Auth Required**: Yes (Trip owner)
*   **Path Parameters**:
    *   `id`: UUID of the trip.
    *   `offer_id`: UUID of the offer to accept.
*   **Success Response (200 OK)**:
    ```json
    {
      "message": "Offer accepted successfully",
      "data": {
        "id": "uuid-of-trip",
        "owner_id": "uuid-of-traveler",
        "guide_id": "uuid-of-accepted-guide",
        "status": "booked",
        // ... other trip fields
      }
    }
    ```
*   **Error Response (404 Not Found)**:
    ```json
    { "error": "Trip not found or unauthorized" }
    ```
    ```json
    { "error": "Offer not found" }
    ```

### `POST /api/v1/trips/:id/mark_finished`
Marks a trip as 'finished'. Can be done by the trip owner or the assigned guide.

*   **Auth Required**: Yes (Trip owner or assigned guide)
*   **Path Parameters**:
    *   `id`: UUID of the trip.
*   **Success Response (200 OK)**:
    ```json
    {
      "data": {
        "id": "uuid-of-trip",
        "status": "finished",
        // ... other trip fields
      }
    }
    ```
*   **Error Response (403 Forbidden)**:
    ```json
    { "error": "Unauthorized" }
    ```

---

## 7. Booking & Offer Endpoints (`/api/v1/bookings`)

### `POST /api/v1/bookings`
Creates a new booking (e.g., for a traveler booking a trip directly, or an offer from a guide).

*   **Auth Required**: Yes (Any role)
*   **Request Body**:
    ```json
    {
      "trip_id": "uuid-of-trip",
      "role": "traveler", // or 'guide'
      "price_offered": 150.00 // Optional, if applicable
    }
    ```
*   **Success Response (201 Created)**:
    ```json
    {
      "message": "Booking/Offer created successfully",
      "data": {
        "id": "uuid-of-booking",
        "trip_id": "uuid-of-trip",
        "user_id": "uuid-of-user",
        "role": "traveler",
        "status": "pending",
        "price_offered": "150.00",
        "created_at": "2023-10-27T10:00:00.000Z"
      }
    }
    ```
*   **Error Response (404 Not Found)**:
    ```json
    { "error": "Trip not found" }
    ```

---

## 8. Friendship Endpoints (`/api/v1/friends`)

### `POST /api/v1/friends/requests`
Sends a friend request to another user.

*   **Auth Required**: Yes (Any role)
*   **Request Body**:
    ```json
    {
      "to_user_id": "uuid-of-target-user",
      "message": "Hi, let's be friends!" // Optional
    }
    ```
*   **Success Response (201 Created)**:
    ```json
    {
      "data": {
        "id": "uuid-of-request",
        "from_user_id": "uuid-of-sender",
        "to_user_id": "uuid-of-target-user",
        "status": "pending",
        "message": "Hi, let's be friends!",
        "created_at": "2023-10-27T10:00:00.000Z"
      }
    }
    ```
*   **Error Response (400 Bad Request)**:
    ```json
    { "error": "You cannot send a friend request to yourself." }
    ```

### `GET /api/v1/friends/requests`
Retrieves all pending friend requests received by the authenticated user.

*   **Auth Required**: Yes (Any role)
*   **Success Response (200 OK)**:
    ```json
    {
      "data": [
        {
          "id": "uuid-of-request",
          "from_user_id": "uuid-of-sender",
          "to_user_id": "uuid-of-receiver",
          "status": "pending",
          "message": "Hi, let's be friends!",
          "created_at": "2023-10-27T10:00:00.000Z",
          "from_user": { /* Sender's User object */ }
        }
      ]
    }
    ```

### `POST /api/v1/friends/requests/:id/respond`
Responds to a friend request (accept or reject).

*   **Auth Required**: Yes (Receiver of the request)
*   **Path Parameters**:
    *   `id`: UUID of the friend request.
*   **Request Body**:
    ```json
    {
      "action": "accept" // or "reject"
    }
    ```
*   **Success Response (200 OK)**:
    ```json
    { "message": "Friend request accepted" }
    ```
    ```json
    { "message": "Friend request rejected" }
    ```
*   **Error Response (404 Not Found)**:
    ```json
    { "error": "Request not found or unauthorized" }
    ```
*   **Error Response (400 Bad Request)**:
    ```json
    { "error": "Invalid action" }
    ```

### `GET /api/v1/friends`
Retrieves the list of friends for the authenticated user.

*   **Auth Required**: Yes (Any role)
*   **Success Response (200 OK)**:
    ```json
    {
      "data": [
        {
          "id": "uuid-of-friend-user",
          "first_name": "Friend",
          "last_name": "One",
          "avatar_url": "http://example.com/friend_avatar.jpg",
          // ... other public user fields
        }
      ]
    }
    ```

---

## 9. Conversation & Message Endpoints (`/api/v1/conversations`)

### `POST /api/v1/conversations`
Creates a new direct or group conversation.

*   **Auth Required**: Yes (Any role)
*   **Request Body**:
    ```json
    {
      "type": "direct", // or 'group' (default: 'direct')
      "title": "Trip Planning Chat", // Optional, for group chats
      "member_ids": ["uuid-of-user-2", "uuid-of-user-3"] // Array of user IDs to include
    }
    ```
*   **Success Response (201 Created)**:
    ```json
    {
      "data": {
        "id": "uuid-of-conversation",
        "type": "direct",
        "title": null,
        "created_at": "2023-10-27T10:00:00.000Z"
      }
    }
    ```
*   **Error Response (400 Bad Request)**:
    ```json
    { "error": "Member IDs are required" }
    ```

### `GET /api/v1/conversations`
Retrieves a list of conversations the authenticated user is a part of.

*   **Auth Required**: Yes (Any role)
*   **Success Response (200 OK)**:
    ```json
    {
      "data": [
        {
          "id": "uuid-of-conversation",
          "type": "direct",
          "title": null,
          "created_at": "2023-10-27T10:00:00.000Z",
          "Users": [ /* Array of ConversationMember User objects */ ]
        }
      ]
    }
    ```

### `GET /api/v1/conversations/:id/messages`
Retrieves messages for a specific conversation.

*   **Auth Required**: Yes (User must be a member of the conversation)
*   **Path Parameters**:
    *   `id`: UUID of the conversation.
*   **Query Parameters**:
    *   `limit`: (Optional) Number of messages to retrieve (default: 20).
    *   `offset`: (Optional) Offset for pagination (default: 0).
*   **Success Response (200 OK)**:
    ```json
    {
      "data": [
        {
          "id": "uuid-of-message",
          "conversation_id": "uuid-of-conversation",
          "sender_id": "uuid-of-sender",
          "content": "Hello everyone!",
          "content_type": "text",
          "attachments": null,
          "status": "sent",
          "edited_at": null,
          "created_at": "2023-10-27T10:00:00.000Z",
          "sender": { /* Sender's User object */ }
        }
      ],
      "total": 1
    }
    ```
*   **Error Response (403 Forbidden)**:
    ```json
    { "error": "Access denied" }
    ```

### `POST /api/v1/conversations/:id/messages`
Sends a new message to a specific conversation. This also triggers a WebSocket event.

*   **Auth Required**: Yes (User must be a member of the conversation)
*   **Path Parameters**:
    *   `id`: UUID of the conversation.
*   **Request Body**:
    ```json
    {
      "content": "This is a new message.",
      "content_type": "text", // Optional: 'text', 'image', 'system' (default: 'text')
      "attachments": { "image_url": "http://example.com/image.jpg" } // Optional
    }
    ```
*   **Success Response (201 Created)**:
    ```json
    {
      "data": {
        "id": "uuid-of-message",
        "conversation_id": "uuid-of-conversation",
        "sender_id": "uuid-of-sender",
        "content": "This is a new message.",
        "content_type": "text",
        "attachments": null,
        "status": "sent",
        "edited_at": null,
        "created_at": "2023-10-27T10:00:00.000Z"
      }
    }
    ```
*   **Error Response (403 Forbidden)**:
    ```json
    { "error": "Access denied" }
    ```

---

## 10. Notification Endpoints (`/api/v1/notifications`)

### `GET /api/v1/notifications`
Retrieves notifications for the authenticated user.

*   **Auth Required**: Yes (Any role)
*   **Query Parameters**:
    *   `is_read`: (Optional) Filter by read status (`true` or `false`).
    *   `page`: (Optional) Page number (default: 1).
    *   `limit`: (Optional) Number of results per page (default: 10).
*   **Success Response (200 OK)**:
    ```json
    {
      "total": 1,
      "data": [
        {
          "id": "uuid-of-notification",
          "user_id": "uuid-of-recipient",
          "actor_id": "uuid-of-actor",
          "type": "offer",
          "payload": { "trip_id": "uuid-of-trip", "offer_id": "uuid-of-offer" },
          "is_read": false,
          "created_at": "2023-10-27T10:00:00.000Z"
        }
      ]
    }
    ```

### `POST /api/v1/notifications/mark_read`
Marks one or more notifications as read.

*   **Auth Required**: Yes (Any role)
*   **Request Body**:
    ```json
    {
      "ids": ["uuid-of-notification-1", "uuid-of-notification-2"]
    }
    ```
*   **Success Response (200 OK)**:
    ```json
    { "message": "Notifications marked as read" }
    ```
*   **Error Response (400 Bad Request)**:
    ```json
    { "error": "Notification IDs must be an array" }
    ```

---

## 11. Media Endpoints (`/api/v1/media`)

### `POST /api/v1/media`
Uploads a new media file (e.g., image).

*   **Auth Required**: Yes (Any role)
*   **Request Body**: `multipart/form-data`
    *   `image`: The file to upload.
    *   `owner_type`: (`user`, `tour`, `trip`, `msg`) Type of entity this media belongs to.
    *   `owner_id`: UUID of the owner entity.
*   **Success Response (201 Created)**:
    ```json
    {
      "id": "uuid-of-media",
      "url": "/resource/images/image-filename.jpg"
    }
    ```
*   **Error Response (400 Bad Request)**:
    ```json
    { "error": "No file uploaded." }
    ```

### `DELETE /api/v1/media/:id`
Deletes a media file. Only the owner can delete.

*   **Auth Required**: Yes (Media owner)
*   **Path Parameters**:
    *   `id`: UUID of the media file.
*   **Success Response (204 No Content)**: (No body returned)
*   **Error Response (404 Not Found)**:
    ```json
    { "error": "Media not found" }
    ```
*   **Error Response (403 Forbidden)**:
    ```json
    { "error": "Unauthorized" }
    ```

---

## 12. News/Article Endpoints (`/api/v1/news`)

### `GET /api/v1/news`
Retrieves a list of news articles.

*   **Auth Required**: No
*   **Query Parameters**:
    *   `page`: (Optional) Page number (default: 1).
    *   `limit`: (Optional) Number of results per page (default: 10).
    *   `tag`: (Optional) Filter by a specific tag.
*   **Success Response (200 OK)**:
    ```json
    {
      "total": 1,
      "data": [
        {
          "id": "uuid-of-news",
          "title": "New Travel Destinations for 2024",
          "body": "...",
          "excerpt": "Discover exciting new places...",
          "author_id": "uuid-of-author",
          "date_published": "2023-10-27T10:00:00.000Z",
          "tags": ["travel", "news"],
          "image_url": "http://example.com/news_banner.jpg",
          "created_at": "2023-10-27T10:00:00.000Z",
          "updated_at": "2023-10-27T10:00:00.000Z",
          "author": { /* Author's User object */ }
        }
      ]
    }
    ```

### `GET /api/v1/news/:id`
Retrieves details of a specific news article.

*   **Auth Required**: No
*   **Path Parameters**:
    *   `id`: UUID of the news article.
*   **Success Response (200 OK)**:
    ```json
    {
      "data": {
        "id": "uuid-of-news",
        "title": "New Travel Destinations for 2024",
        "body": "...",
        "excerpt": "Discover exciting new places...",
        "author_id": "uuid-of-author",
        "date_published": "2023-10-27T10:00:00.000Z",
        "tags": ["travel", "news"],
        "image_url": "http://example.com/news_banner.jpg",
        "created_at": "2023-10-27T10:00:00.000Z",
        "updated_at": "2023-10-27T10:00:00.000Z",
        "author": { /* Author's User object */ }
      }
    }
    ```
*   **Error Response (404 Not Found)**:
    ```json
    { "error": "News not found" }
    ```

---

## 13. Search Endpoints (`/api/v1/search`)

### `GET /api/v1/search`
Performs a unified search across guides, tours, and news.

*   **Auth Required**: No
*   **Query Parameters**:
    *   `q`: (Required) The search query string.
    *   `type`: (Optional) Filter search results by type (`guide`, `tour`, `news`). If omitted, searches all types.
    *   `page`: (Optional) Page number (default: 1).
    *   `limit`: (Optional) Number of results per page (default: 10).
*   **Success Response (200 OK)**:
    ```json
    {
      "guides": {
        "total": 1,
        "data": [ { /* Guide object */ } ]
      },
      "tours": {
        "total": 1,
        "data": [ { /* Tour object */ } ]
      },
      "news": {
        "total": 0,
        "data": []
      }
    }
    ```
*   **Error Response (400 Bad Request)**:
    ```json
    { "error": "Query parameter \"q\" is required." }
    ```

---

## 14. WebSocket Events

The WebSocket server is available at the same host and port as the HTTP API.
Example: `ws://localhost:5000`

### Client-to-Server Events (Client emits)

#### `authenticate`
Authenticates the client and joins them to a private user room for notifications.

*   **Payload**: `userId` (string, UUID of the authenticated user)
*   **Example**:
    ```javascript
    socket.emit('authenticate', 'uuid-of-authenticated-user');
    ```

#### `join_conversation`
Joins the client to a specific conversation room to receive messages.

*   **Payload**: `conversationId` (string, UUID of the conversation)
*   **Example**:
    ```javascript
    socket.emit('join_conversation', 'uuid-of-conversation');
    ```

#### `typing`
Notifies other members in a conversation that the user is typing.

*   **Payload**: `{ conversationId: string, userId: string }`
*   **Example**:
    ```javascript
    socket.emit('typing', { conversationId: 'uuid-of-conversation', userId: 'uuid-of-typing-user' });
    ```

#### `stop_typing`
Notifies other members in a conversation that the user has stopped typing.

*   **Payload**: `{ conversationId: string, userId: string }`
*   **Example**:
    ```javascript
    socket.emit('stop_typing', { conversationId: 'uuid-of-conversation', userId: 'uuid-of-typing-user' });
    ```

### Server-to-Client Events (Server emits)

#### `new_message`
Broadcasts a new message to all clients in a conversation room.

*   **Payload**: `message` (object, the full message object from the database)
*   **Emitted to**: `conversation_<conversationId>` room
*   **Example Payload**:
    ```json
    {
      "id": "uuid-of-message",
      "conversation_id": "uuid-of-conversation",
      "sender_id": "uuid-of-sender",
      "content": "This is a new message.",
      "content_type": "text",
      "attachments": null,
      "status": "sent",
      "edited_at": null,
      "created_at": "2023-10-27T10:00:00.000Z"
    }
    ```

#### `notification`
Sends a real-time notification to a specific user.

*   **Payload**: `notification` (object, the full notification object from the database)
*   **Emitted to**: `user_<userId>` room
*   **Example Payload**:
    ```json
    {
      "id": "uuid-of-notification",
      "user_id": "uuid-of-recipient",
      "actor_id": "uuid-of-actor",
      "type": "offer", // or 'accept', 'system', 'review', 'friend_request'
      "payload": { "trip_id": "uuid-of-trip", "offer_id": "uuid-of-offer" },
      "is_read": false,
      "created_at": "2023-10-27T10:00:00.000Z"
    }
    ```
