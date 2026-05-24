import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'core/network/connectivity_service.dart';
import 'core/theme/app_theme.dart';
import 'viewmodels/user_profile_viewmodel.dart';
import 'views/screens/main_screen.dart';
import 'views/screens/user_profile_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Prevent google_fonts from crashing when fonts.gstatic.com is unreachable.
  // Fonts will gracefully fall back to the system default (Roboto on Android).
  GoogleFonts.config.allowRuntimeFetching = false;

  // Force dark status bar icons on transparent status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // Lock to portrait
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const SocialApp());
}

class SocialApp extends StatelessWidget {
  const SocialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Global connectivity service — watched by NoNetworkBanner
        ChangeNotifierProvider(create: (_) => ConnectivityService()),
      ],
      child: MaterialApp(
        title: 'Pulse — Social',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const MainScreen(),
        // Named route for user profile (used from feed)
        onGenerateRoute: (settings) {
          if (settings.name == '/profile') {
            final args = settings.arguments as Map<String, dynamic>;
            final userId = args['userId'] as int;
            final cachedUser = args['cachedUser'];
            return MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider(
                create: (_) => UserProfileViewModel(),
                child: UserProfileScreen(
                  userId: userId,
                  cachedUser: cachedUser,
                ),
              ),
            );
          }
          return null;
        },
      ),
    );
  }
}
