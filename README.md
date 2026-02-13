# 🍳 Clip2Cook - AI Recipe Extractor

Transform cooking videos from YouTube and TikTok into structured recipes using AI.

## 🏆 RevenueCat Shipyard 2026 Contest Entry

Built for Eitan Bernath's challenge: "From saved recipe to dinner made"

## 🚀 Features

- **Video Analysis**: Extract recipes from YouTube & TikTok videos
- **AI-Powered**: Uses Gemini AI for multimodal analysis
- **Multi-language**: Supports French and English
- **Flutter App**: Beautiful mobile interface
- **Production Ready**: Docker deployment with security

## 🏗️ Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Flutter App   │───▶│  Backend API    │───▶│   AI Services   │
│                 │    │                 │    │                 │
│ • Recipe UI     │    │ • Video Download│    │ • Gemini AI     │
│ • User Auth     │    │ • Audio Extract │    │ • Groq Whisper  │
│ • RevenueCat    │    │ • Recipe Parse  │    │ • FFmpeg        │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## 🛠️ Tech Stack

### Backend
- **Node.js** + **Fastify** - High-performance API
- **Gemini 1.5 Flash** - Multimodal AI analysis
- **Groq Whisper** - Fast audio transcription
- **FFmpeg** - Audio extraction
- **Supabase** - Database & auth
- **Docker** - Containerized deployment

### Frontend
- **Flutter** - Cross-platform mobile app
- **RevenueCat** - Subscription management
- **Provider** - State management

### DevOps
- **Docker Compose** - Multi-service orchestration
- **Nginx** - Reverse proxy & load balancing
- **GitHub Actions** - CI/CD pipeline

## 🚀 Quick Start

### Prerequisites

- Node.js 18+
- Flutter 3.10+
- Docker & Docker Compose
- FFmpeg

### Backend Setup

1. **Clone the repository**
```bash
git clone https://github.com/NICE-DEV226/Clip2Cook.git
cd Clip2Cook
```

2. **Configure environment**
```bash
cd backend
cp .env.example .env
```

3. **Set your API keys in `.env`**
```bash
# Get from https://aistudio.google.com/
GEMINI_API_KEY=your_gemini_key_here

# Get from https://console.groq.com/
GROQ_API_KEY=your_groq_key_here

# Generate secure keys
SECURE_API_KEY=your_secure_api_key
ADMIN_API_KEY=your_admin_key

# Supabase keys
ANON_KEY=your_supabase_anon_key
```

4. **Install dependencies & start**
```bash
npm install
npm start
```

### Flutter Setup

1. **Navigate to Flutter app**
```bash
cd flutter-app
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Update API configuration**
```dart
// lib/services/clip2cook_api.dart
static const String baseUrl = 'http://localhost:3000/api/v1';
```

4. **Run the app**
```bash
flutter run
```

## 🐳 Docker Deployment

### Development
```bash
docker-compose up -d
```

### Production
```bash
# Set production environment variables
cp .env.example .env.production

# Deploy with production config
docker-compose -f docker-compose.prod.yml up -d
```

## 📱 API Documentation

### Analyze Video
```http
POST /api/v1/analyze-video
Content-Type: application/json
x-api-key: your_api_key
x-user-id: user_123

{
  "video_url": "https://youtube.com/watch?v=...",
  "language": "en"
}
```

### Response
```json
{
  "success": true,
  "data": {
    "recipe": {
      "id": "uuid",
      "title": "Chocolate Chip Cookies",
      "ingredients": ["2 cups flour", "1 cup sugar"],
      "instructions": ["Mix ingredients", "Bake 12 minutes"],
      "cookTime": 25,
      "servings": 12
    },
    "analysis": {
      "confidence_score": 0.95,
      "processing_time_ms": 45000
    }
  }
}
```

## 🔒 Security Features

- **API Key Authentication** - Secure endpoint access
- **Rate Limiting** - Prevent abuse (2 req/min for analysis)
- **Input Validation** - Strict URL and parameter validation
- **File Cleanup** - Automatic temporary file removal
- **CORS Protection** - Configured for production domains
- **Security Headers** - Helmet.js protection

## 📊 Monitoring & Analytics

- **Health Checks** - `/health` endpoint
- **User Analytics** - Usage tracking and quotas
- **Error Logging** - Structured logging with context
- **Performance Metrics** - Processing time tracking

## 🎯 Production Checklist

- [ ] Set production API keys
- [ ] Configure domain and SSL
- [ ] Set up monitoring alerts
- [ ] Configure backup strategy
- [ ] Test load balancing
- [ ] Verify security headers

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🏆 Contest Submission

This project is submitted to the **RevenueCat Shipyard 2026** contest for **Eitan Bernath's challenge**.

**Problem Solved**: People save recipe videos but never actually cook them. Clip2Cook bridges the gap by instantly converting video inspiration into actionable, structured recipes.

## 🙏 Acknowledgments

- **Eitan Bernath** - For the inspiring challenge
- **RevenueCat** - For the amazing contest
- **Google Gemini** - For powerful AI capabilities
- **Groq** - For lightning-fast transcription

---

**Made with ❤️ for the RevenueCat Shipyard 2026 Contest**