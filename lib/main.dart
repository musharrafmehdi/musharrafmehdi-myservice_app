import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/main_navigation.dart';
import 'utils/colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Optimize image cache for better performance
  PaintingBinding.instance.imageCache.maximumSize = 100;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 50 * 1024 * 1024; // 50 MB

  // Set preferred orientations
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]).then((_) {
    runApp(const MyApp());
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyService App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: Colors.white,

        //  Be Vietnam Pro font
        fontFamily: 'BeVietnamPro',  // Primary font
        fontFamilyFallback: const ['AlbertSans'],  // Fallback font

        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,  // primary color
        ),
        useMaterial3: true,

        //  Text theme with font applied
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w700),
          displayMedium: TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w700),
          displaySmall: TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w600),
          headlineLarge: TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w700),
          headlineMedium: TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w600),
          headlineSmall: TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w600),
          titleLarge: TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w700),
          titleMedium: TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w600),
          titleSmall: TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w600),
          bodyLarge: TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w400),
          bodyMedium: TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w400),
          bodySmall: TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w400),
          labelLarge: TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w700),
          labelMedium: TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w600),
          labelSmall: TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w600),
        ),

        // Optimize scroll physics
        scrollbarTheme: const ScrollbarThemeData(
          thumbVisibility: MaterialStatePropertyAll(false),
        ),
      ),
      // Start directly with MainNavigation (skip splash screen for better performance)
      home: const MainNavigation(),
      // Or if you want splash screen first, use:
      // home: const SplashScreen(),

      // Optimize route transitions
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
          child: child!,
        );
      },
    );
  }
}
