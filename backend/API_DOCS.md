# Stitch AI Recipe Finder - Backend API Documentation

## Base URL
`http://localhost:3000/api/v1`

## Authentication

### Register
`POST /auth/register`
- **Body**: `{ "email": "user@example.com", "password": "password123", "name": "John Doe" }`
- **Response**: `{ "status": "success", "data": { "user": {...}, "token": "..." } }`

### Login
`POST /auth/login`
- **Body**: `{ "email": "user@example.com", "password": "password123" }`
- **Response**: `{ "status": "success", "data": { "user": {...}, "token": "..." } }`

### Get Current User
`GET /auth/me`
- **Headers**: `Authorization: Bearer <token>`
- **Response**: `{ "status": "success", "data": { "user": {...} } }`

---

## Users

### Get My Profile
`GET /users/me`
- **Headers**: `Authorization: Bearer <token>`

### Update Profile
`PATCH /users/me`
- **Body**: `{ "name": "New Name" }`

### Delete Account
`DELETE /users/me`

---

## Videos (Analysis)

### Analyze Video
`POST /videos`
- **Body**: `{ "videoUrl": "https://example.com/video.mp4" }`
- **Description**: Starts an asynchronous analysis process. Returns a video object with status `PENDING`.

### Get Video Status
`GET /videos/:id/status`
- **Response**: Returns the video object. Check `status` field (`PENDING`, `PROCESSING`, `COMPLETED`).
- **Note**: When `COMPLETED`, `analysisResult` contains the recipe data found.

### Get Analysis History
`GET /videos/history`

---

## Recipes

### Generate Recipe from Video Result
`POST /recipes/from-video`
- **Body**: `{ "videoId": "uuid-here" }`
- **Description**: Creates a permanent Recipe record from a completed video analysis.

### Get All Recipes
`GET /recipes`

### Get Recipe Details
`GET /recipes/:id`

### Toggle Favorite
`POST /recipes/:id/favorite`

---

## Shopping Lists

### Create List
`POST /shopping-lists`
- **Body**: `{ "items": ["Item 1", "Item 2"] }`

### Get List
`GET /shopping-lists/:id`

---

## Subscriptions

### Get Subscription Status
`GET /subscriptions/me`

### Upgrade to Premium
`POST /subscriptions/upgrade`

### Cancel Subscription
`POST /subscriptions/cancel`
