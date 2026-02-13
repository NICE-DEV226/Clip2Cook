# Clip2Cook Backend

Backend service that transforms cooking videos from YouTube and TikTok into structured recipe JSON data.

## Features

- Download videos from YouTube and TikTok
- Extract audio using FFmpeg
- Analyze audio content using Gemini AI
- Generate structured recipe JSON
- Automatic cleanup of temporary files

## Setup

1. Install dependencies:
```bash
npm install
```

2. Copy environment configuration:
```bash
cp .env.example .env
```

3. Configure your environment variables in `.env`:
   - Set your `GEMINI_API_KEY`
   - Adjust timeouts and limits as needed

4. Start the development server:
```bash
npm run dev
```

## API Endpoints

### POST /api/v1/analyze-video

Analyze a cooking video and extract recipe information.

**Request Body:**
```json
{
  "video_url": "https://youtube.com/watch?v=...",
  "language": "en"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "recipe_name": "Chocolate Chip Cookies",
    "ingredients": [
      {
        "name": "flour",
        "quantity": "2 cups"
      }
    ],
    "steps": [
      "Mix ingredients",
      "Bake for 12 minutes"
    ],
    "calories": {
      "total": 2400,
      "per_serving": 200,
      "method": "estimated"
    },
    "similar_meals": ["Sugar cookies", "Oatmeal cookies"]
  }
}
```

## Development

- `npm start` - Start production server
- `npm run dev` - Start development server with auto-reload
- `npm test` - Run tests
- `npm run test:watch` - Run tests in watch mode
- `npm run test:coverage` - Run tests with coverage report

## Project Structure

```
src/
├── app.js                 # Main application entry point
├── controllers/           # Request handlers
├── routes/               # API route definitions
├── services/             # Business logic services
└── utils/                # Utility functions
```

## Requirements

- Node.js 18+
- FFmpeg installed on system
- Gemini API key