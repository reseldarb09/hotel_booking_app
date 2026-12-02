import 'package:flutter/material.dart';
import 'pages/signup_page.dart';
import 'pages/login_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/room_list_page.dart';

// Entry point: Flutter calls main() first, and runApp() mounts the root widget.
void main() {
  runApp(const HotelBookingApp());
}

// Root widget of the app. StatelessWidget because the theme and routes never change.
class HotelBookingApp extends StatelessWidget {
  const HotelBookingApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Brand colors defined once so every page shares the same palette.
    const skyBlue = Color(0xFF0284C7);   // Vibrant Sky Blue (Primary)
    const softSkyBg = Color(0xFFF0F9FF); // Light Sky White (Background)
    const blushPink = Color(0xFFEC4899); // Accent Pink (Secondary)

    return MaterialApp(
      title: 'Hera Palace Hotel',
      debugShowCheckedModeBanner: false, // Hides the red "DEBUG" banner (cleaner screenshots)
      theme: ThemeData(
        useMaterial3: true, // Use the Material 3 design system
        scaffoldBackgroundColor: softSkyBg, // Default page background

        // Generates a full color scheme from the seed color,
        // then overrides specific colors with our brand colors.
        colorScheme: ColorScheme.fromSeed(
          seedColor: skyBlue,
          primary: skyBlue,
          secondary: blushPink,
          surface: Colors.white, // Cards and sheets are white
        ),

        // Style for every AppBar: blue bar, white text/icons, no shadow.
        appBarTheme: const AppBarTheme(
          backgroundColor: skyBlue,
          foregroundColor: Colors.white,
          elevation: 0,
        ),

        // Chips (e.g. room tags) get a light pink background with pink text.
        // withValues(alpha:) makes the color translucent.
        chipTheme: ChipThemeData(
          backgroundColor: blushPink.withValues(alpha: 0.12),
          labelStyle: const TextStyle(
            color: blushPink,
            fontWeight: FontWeight.w600,
          ),
          side: BorderSide.none, // No outline
        ),

        // Slider (price preference): blue track, pink thumb.
        sliderTheme: SliderThemeData(
          activeTrackColor: skyBlue,
          thumbColor: blushPink,
          inactiveTrackColor: skyBlue.withValues(alpha: 0.2),
        ),

        // Checkbox (facilities): pink when ticked, default style otherwise.
        // Returning null means "use the default color".
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return blushPink;
            return null;
          }),
        ),

        // Radio button (room type): same pink-when-selected behavior.
        radioTheme: RadioThemeData(
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return blushPink;
            return null;
          }),
        ),

        // Style for every TextField/TextFormField (signup and login forms).
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          // Default border, and the border when the field is idle.
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: skyBlue.withValues(alpha: 0.3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: skyBlue.withValues(alpha: 0.3)),
          ),
          // Thicker pink border when the user is typing in the field.
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: blushPink, width: 2),
          ),
        ),

        // Style for every ElevatedButton: full width, 52px tall, rounded.
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: skyBlue,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),

      // The app opens on the Login page.
      initialRoute: '/login',

      // Named routes: navigate with Navigator.pushNamed(context, '/rooms').
      routes: {
        '/signup': (context) => const SignupPage(),
        '/login': (context) => const LoginPage(),
        '/dashboard': (context) => const DashboardPage(),
        '/rooms': (context) => const RoomListPage(),
      },
    );
  }
}