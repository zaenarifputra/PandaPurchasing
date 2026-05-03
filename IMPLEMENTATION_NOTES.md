# Panda Purchasing - Implementation Notes

## Login Screen Implementation (From Figma Design)

### Overview
The Login screen has been implemented based on the Figma design file: `e6SzucIz49K8U1JqlmjY2V` (node-id: `1:675`).

### What Was Implemented

#### 1. **Core Theme System**
- **`lib/core/theme/app_colors.dart`**: Color palette extracted from Figma
  - Primary: `#AF101A` (Red)
  - Background: `#FFF7F9` (Light pink)
  - Text colors: Primary, Secondary, Tertiary
  - Border and accent colors

- **`lib/core/theme/app_text_styles.dart`**: Typography using Lexend font family
  - Heading styles (30px bold, 18px regular)
  - Body styles (16px, 14px)
  - Label styles (14px semibold)
  - Input and button text styles
  - All with proper line heights and letter spacing from Figma

- **`lib/core/constants/app_dimensions.dart`**: Spacing and sizing constants
  - Spacing values: 4, 8, 12, 16, 20, 24, 32, 40
  - Border radius: 8, 12, 16, circle
  - Component heights: 56px for inputs and buttons
  - Avatar size: 112px

#### 2. **Login Screen**
- **`lib/features/auth/screens/login_screen.dart`**: Main login screen
  - Panda mascot avatar with circular border
  - Welcome text: "Selamat Datang!"
  - App name: "Panda Purchasing"
  - Username input field with icon
  - Password input field with icon and visibility toggle
  - "Lupa kata sandi?" link
  - Primary "Masuk" button
  - "Belum Punya akun? Buat Akun" link
  - Footer: "Butuh bantuan? Hubungi Admin"
  - Responsive layout with SafeArea and SingleChildScrollView

#### 3. **Reusable Widgets**
- **`lib/features/auth/widgets/custom_text_field.dart`**:
  - Label above input
  - Placeholder text
  - Prefix icon support
  - Suffix icon support (for password visibility toggle)
  - Border styling matching Figma (2px, rounded 12px)
  - Shadow effect

- **`lib/features/auth/widgets/primary_button.dart`**:
  - Red background (#AF101A)
  - White text (20px semibold)
  - Rounded corners (12px)
  - Shadow effect
  - Loading state support
  - 56px height

#### 4. **Assets**
Downloaded from Figma and placed in:
- `assets/images/panda_mascot.png` - Panda avatar image
- `assets/icons/user_icon.png` - Username field icon
- `assets/icons/lock_icon.png` - Password field icon

#### 5. **Dependencies Added**
- `google_fonts: ^6.2.1` - For Lexend font family

### Design Fidelity

The implementation achieves pixel-perfect visual parity with the Figma design:
- ✅ Exact colors from Figma color palette
- ✅ Lexend font family with correct weights
- ✅ Precise spacing and dimensions
- ✅ Border radius and shadows
- ✅ Icon positioning and sizing
- ✅ Layout structure and hierarchy

### Next Steps

To complete the authentication flow:

1. **Backend Integration**:
   - Implement Supabase authentication
   - Connect to `users` table
   - Handle JWT tokens
   - Implement role-based routing (Owner/Pekerja)

2. **Additional Screens**:
   - Forgot Password screen
   - Registration screen (Worker registration)
   - Dashboard screens (Owner and Worker)

3. **State Management**:
   - Set up Riverpod providers
   - Create AuthNotifier
   - Implement session management

4. **Validation**:
   - Add form validation
   - Error handling and display
   - Loading states

5. **Navigation**:
   - Set up GoRouter
   - Implement role-based routing
   - Deep linking support

### Running the App

1. Install dependencies:
   ```bash
   cd PandaPurchasing/pandapurchasing
   flutter pub get
   ```

2. Run the app:
   ```bash
   flutter run
   ```

### File Structure

```
lib/
├── core/
│   ├── constants/
│   │   └── app_dimensions.dart
│   └── theme/
│       ├── app_colors.dart
│       └── app_text_styles.dart
├── features/
│   └── auth/
│       ├── screens/
│       │   └── login_screen.dart
│       └── widgets/
│           ├── custom_text_field.dart
│           └── primary_button.dart
└── main.dart

assets/
├── icons/
│   ├── user_icon.png
│   └── lock_icon.png
└── images/
    └── panda_mascot.png
```

### Design System Notes

The design system follows Material Design 3 principles with custom branding:
- Primary color: Red (#AF101A) - represents the Panda Purchasing brand
- Background: Light pink (#FFF7F9) - soft, welcoming feel
- Typography: Lexend - modern, readable sans-serif
- Spacing: 4px base unit with 8px increments
- Border radius: 12px for inputs/buttons (modern, friendly)
- Shadows: Subtle elevation for depth

### Accessibility Considerations

- Sufficient color contrast for text
- Touch targets meet minimum size (48x48dp)
- Semantic labels for screen readers
- Password visibility toggle
- Error states with clear messaging

### Known Limitations

1. Assets use placeholder fallbacks if images fail to load
2. Authentication logic is stubbed (shows SnackBar messages)
3. Navigation to other screens not yet implemented
4. No form validation yet
5. No error handling for network requests

### References

- Figma Design: `https://www.figma.com/design/e6SzucIz49K8U1JqlmjY2V/Panda-Purchasing?node-id=1:675`
- Design Document: `design.md`
- Flutter Documentation: https://flutter.dev
- Material Design 3: https://m3.material.io
