# MyService App - Airbnb-like Flutter Application

A complete Flutter application inspired by Airbnb's interface, designed for property rental services.

## Features

### 🏠 Home Screen
- Search bar with location, date, and guest selection
- Category filters (Beach, Mountains, City, etc.)
- Featured property listings with horizontal scroll
- Popular destinations showcase
- Clean, modern UI following Airbnb's design language

### 🔍 Explore Screen
- Grid view of all properties
- Filter chips for quick category selection
- Advanced filter modal with price range and property type
- Responsive property cards with images and ratings

### ❤️ Favorites (Wishlists)
- Save favorite properties
- Organized wishlist collections
- Quick access to saved items
- Remove items from favorites

### 📅 Bookings (Trips)
- Upcoming and past bookings tabs
- Detailed booking information
- Check-in/check-out dates
- Guest count and total price
- Contact host and view details buttons

### 👤 Profile
- User account management
- Personal information settings
- Payment and payout options
- Notifications preferences
- Host resources
- Support and help center
- Legal information (Terms, Privacy)

### 🏡 Property Details
- Full-screen image gallery
- Property information (guests, bedrooms, beds, bathrooms)
- Host information with profile picture
- Detailed description
- Amenities list
- Reviews and ratings
- Reserve/booking button
- Favorite and share options

### 🔎 Search Screen
- Location search
- Date picker for check-in/check-out
- Guest counter
- Recent searches
- Full-featured search functionality

## Project Structure

```
myservice_app/
├── lib/
│   ├── main.dart                    # App entry point and navigation
│   ├── models/
│   │   └── property.dart           # Data models for Property and Booking
│   ├── screens/
│   │   ├── home_screen.dart        # Main home screen
│   │   ├── explore_screen.dart     # Property grid view
│   │   ├── search_screen.dart      # Search interface
│   │   ├── favorites_screen.dart   # Wishlists
│   │   ├── bookings_screen.dart    # User trips
│   │   ├── profile_screen.dart     # User profile
│   │   └── property_detail_screen.dart  # Property details
│   └── widgets/
│       └── property_card.dart      # Reusable property card widget
└── pubspec.yaml                     # Project dependencies
```

## Getting Started

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart SDK
- Android Studio / VS Code with Flutter extensions
- An emulator or physical device

### Installation

1. **Clone or download the project**
   ```bash
   cd myservice_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## Design Highlights

### Color Scheme
- Primary Color: `#FF385C` (Airbnb pink)
- Background: White
- Text: Black and grey tones
- Accent: Grey for secondary elements

### Key Components
1. **Bottom Navigation Bar** - 5 tabs for main app sections
2. **Search Bar** - Prominent search functionality on home screen
3. **Property Cards** - Image, title, location, rating, price
4. **Filter System** - Category chips and advanced filters
5. **Booking Flow** - Date selection, guest count, reservation

### Sample Data
The app includes sample property data with:
- 5 different properties
- Various locations (Miami, New York, Aspen, Bali, Los Angeles)
- Different price points ($159 - $349/night)
- Complete property details (amenities, descriptions, images)
- Host information

## Customization

### Adding Real Data
Replace the `SampleData.getProperties()` method in `lib/models/property.dart` with your backend API calls.

### Changing Colors
Update the theme in `lib/main.dart`:
```dart
theme: ThemeData(
  primaryColor: const Color(0xFFYOURCOLOR),
  // ... other theme properties
)
```

### Adding More Features
- Integrate with Firebase for authentication
- Add payment gateway integration
- Implement real-time booking system
- Add Google Maps for property locations
- Include chat functionality for host-guest communication

## Dependencies

Current dependencies:
- `flutter`: Flutter framework
- `cupertino_icons`: iOS-style icons

To add more dependencies, update `pubspec.yaml`:
```yaml
dependencies:
  http: ^1.1.0  # For API calls
  provider: ^6.0.0  # State management
  # ... other packages
```

## Screenshots Features

The app includes:
- ✅ 5 main navigation screens
- ✅ Property listing and detail views
- ✅ Search functionality
- ✅ Favorites/wishlists
- ✅ Booking management
- ✅ User profile
- ✅ Responsive UI
- ✅ Clean code architecture
- ✅ Reusable widgets

## Future Enhancements

Potential improvements:
- [ ] Backend integration (Firebase, REST API)
- [ ] User authentication (email, social login)
- [ ] Real payment processing
- [ ] Push notifications
- [ ] Advanced search filters
- [ ] Map integration
- [ ] Reviews and ratings system
- [ ] Host dashboard
- [ ] Multi-language support
- [ ] Dark mode

## Notes

- Images use URLs from Unsplash and Pravatar for demonstration
- All data is currently static (sample data)
- The app is designed for both iOS and Android
- Responsive design works on various screen sizes

## License

This is a demonstration project created for educational purposes.

## Support

For questions or issues, please create an issue in the project repository.

---

**Built with Flutter 💙**