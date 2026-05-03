# Setup Instructions for Panda Purchasing

## Prerequisites

- Flutter SDK (3.7.0 or higher)
- Dart SDK (included with Flutter)
- Android Studio or VS Code with Flutter extensions
- An Android device or emulator

## Installation Steps

### 1. Install Dependencies

Navigate to the project directory and run:

```bash
cd PandaPurchasing/pandapurchasing
flutter pub get
```

This will install:
- `google_fonts` package for Lexend font family
- Other Flutter dependencies

### 2. Verify Assets

Ensure the following assets are present:

```
assets/
├── icons/
│   ├── user_icon.png
│   └── lock_icon.png
└── images/
    └── panda_mascot.png
```

These images have been downloaded from the Figma design.

### 3. Run the App

```bash
flutter run
```

Or use your IDE's run button.

### 4. Expected Behavior

When you run the app, you should see:
- A login screen with a panda mascot avatar
- "Selamat Datang!" welcome text
- "Panda Purchasing" app name
- Username input field
- Password input field with visibility toggle
- "Lupa kata sandi?" link
- Red "Masuk" button
- "Belum Punya akun? Buat Akun" link at the bottom
- "Butuh bantuan? Hubungi Admin" footer

### 5. Current Functionality

The login screen is currently a UI-only implementation:
- Input fields accept text
- Password visibility can be toggled
- Buttons show SnackBar messages (not yet connected to backend)
- Form validation is not yet implemented

## Troubleshooting

### Issue: Fonts not loading
**Solution**: Run `flutter pub get` again and restart the app.

### Issue: Images not showing
**Solution**: 
1. Check that assets are in the correct directories
2. Run `flutter clean` then `flutter pub get`
3. Restart the app

### Issue: Build errors
**Solution**:
1. Run `flutter clean`
2. Run `flutter pub get`
3. Restart your IDE
4. Try running again

## Next Development Steps

1. **Backend Integration**:
   - Set up Supabase project
   - Configure authentication
   - Add `supabase_flutter` package
   - Implement login logic

2. **State Management**:
   - Add `flutter_riverpod` package
   - Create AuthNotifier
   - Implement session management

3. **Navigation**:
   - Add `go_router` package
   - Set up routes
   - Implement role-based navigation

4. **Form Validation**:
   - Add validation logic
   - Display error messages
   - Handle loading states

## Project Structure

```
lib/
├── core/
│   ├── constants/
│   │   └── app_dimensions.dart       # Spacing, sizing constants
│   └── theme/
│       ├── app_colors.dart           # Color palette
│       └── app_text_styles.dart      # Typography styles
├── features/
│   └── auth/
│       ├── screens/
│       │   └── login_screen.dart     # Login screen UI
│       └── widgets/
│           ├── custom_text_field.dart # Reusable input field
│           └── primary_button.dart    # Reusable button
└── main.dart                          # App entry point
```

## Design System

The app uses a custom design system based on the Figma design:

### Colors
- Primary: `#AF101A` (Red)
- Background: `#FFF7F9` (Light pink)
- Text Primary: `#201A1A`
- Text Secondary: `#534341`
- Border: `#D8C2BF`

### Typography
- Font Family: Lexend (via Google Fonts)
- Heading 1: 30px Bold
- Heading 2: 18px Regular
- Body: 16px Regular
- Labels: 14px SemiBold

### Spacing
- Base unit: 4px
- Common values: 8, 12, 16, 20, 24, 32, 40

### Components
- Input height: 56px
- Button height: 56px
- Border radius: 12px
- Avatar size: 112px

## Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Google Fonts Package](https://pub.dev/packages/google_fonts)
- [Material Design 3](https://m3.material.io)
- [Figma Design File](https://www.figma.com/design/e6SzucIz49K8U1JqlmjY2V/Panda-Purchasing)

## Support

For issues or questions:
1. Check the `IMPLEMENTATION_NOTES.md` file
2. Review the `design.md` file for system architecture
3. Contact the development team
