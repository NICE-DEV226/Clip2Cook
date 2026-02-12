# Stitch AI Recipe Finder

A Flutter app that extracts recipes from cooking videos using AI technology. The app allows users to upload cooking videos or paste video links to automatically generate recipes with ingredients and instructions.

## Features

- **AI Recipe Extraction**: Upload cooking videos or paste links to extract recipes automatically
- **Recipe Library**: Browse and search through a collection of AI-generated and user-added recipes
- **Recipe Details**: View detailed recipe information with ingredients and step-by-step instructions
- **Smart Shopping List**: Automatically generate shopping lists from recipe ingredients
- **User Profile**: Manage dietary preferences and subscription plans
- **AI Processing**: Real-time AI analysis with animated progress indicators
- **Recipe Filters**: Advanced filtering by cuisine, dietary restrictions, cooking time, and more

## Screens

1. **AI Recipe Finder** - Main screen for video upload and link analysis
2. **Recipe Library** - Grid view of all recipes with search and filtering
3. **Recipe Details** - Detailed view with ingredients and instructions
4. **Smart Shopping List** - Categorized shopping list with AI organization
5. **User Profile & Settings** - Profile management and preferences
6. **AI Processing Analysis** - Real-time processing animation
7. **Recipe Filters Modal** - Advanced filtering options

## Technical Architecture

### State Management
- **Provider**: Used for state management across the app
- **RecipeProvider**: Manages recipe data, bookmarks, and favorites
- **ShoppingListProvider**: Manages shopping list items and categories
- **UserProvider**: Manages user profile and preferences

### Navigation
- **Go Router**: Declarative routing with nested navigation
- **Bottom Navigation**: Persistent navigation bar with 4 main sections

### UI Components
- **Material Design 3**: Modern design system with custom theming
- **Custom Theme**: Consistent color scheme based on brand colors
- **Responsive Design**: Optimized for mobile devices (max width: 480px)

### Data Models
- **RecipeModel**: Complete recipe structure with all properties
- **ShoppingItem**: Shopping list item with category and source tracking
- **UserModel**: User profile with subscription and preferences

## Color Scheme

- **Primary (Mandarin Orange)**: #FF8C32
- **Secondary (Basil Green)**: #5D8736
- **Surface (Chocolate Brown)**: #3C2A21
- **Background (Off-White)**: #FAF9F6
- **Success Green**: #22C55E

## Dependencies

- `flutter`: Flutter SDK
- `cupertino_icons`: iOS style icons
- `material_symbols_icons`: Google Material Symbols icons
- `go_router`: Declarative routing
- `flutter_svg`: SVG rendering support
- `cached_network_image`: Network image caching
- `shimmer`: Loading animation effects
- `provider`: State management

## Getting Started

1. **Prerequisites**
   - Flutter SDK (>=3.10.0)
   - Dart SDK (>=3.0.0)

2. **Installation**
   ```bash
   git clone <repository-url>
   cd stitch_ai_recipe_finder
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

4. **Build for production**
   ```bash
   flutter build apk
   flutter build ios
   ```

## Project Structure

```
lib/
├── app/
│   ├── theme/           # App theme and colors
│   ├── router/          # Navigation configuration
│   └── widgets/         # Shared UI components
├── data/
│   ├── models/          # Data models
│   └── providers/       # State management providers
├── features/
│   ├── ai_recipe_finder/
│   ├── recipe_library/
│   ├── recipe_details/
│   ├── user_profile/
│   ├── smart_shopping_list/
│   ├── ai_processing/
│   └── recipe_filters/
└── main.dart            # App entry point
```

## Key Features Implementation

### AI Recipe Processing
- Animated circular progress indicator
- Real-time step-by-step processing status
- Auto-navigation to recipe details after completion

### Smart Shopping List
- AI-powered categorization by store aisle
- Interactive checkboxes with strike-through animation
- Manual item addition with category assignment

### Recipe Management
- Bookmark and favorite functionality
- Ingredient checklist with interactive checkboxes
- Add ingredients to shopping list with one tap

### User Experience
- Smooth page transitions and animations
- Consistent design language across all screens
- Responsive touch feedback and micro-interactions

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is proprietary and confidential.

## Support

For technical support or questions, please contact the development team.
