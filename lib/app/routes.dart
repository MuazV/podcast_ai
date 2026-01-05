import 'package:flutter/material.dart';
import '../presentation/screens/splash/splash_screen.dart';
import '../presentation/screens/onboarding/onboarding_screen.dart';
import '../presentation/screens/home/home_screen.dart';
import '../presentation/screens/input/text_input_screen.dart';
import '../presentation/screens/settings/podcast_settings_screen.dart';
import '../presentation/screens/processing/processing_screen.dart';
import '../presentation/screens/player/player_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String inputPdf = '/input/pdf';
  static const String inputImage = '/input/image';
  static const String inputText = '/input/text';
  static const String podcastSettings = '/podcast-settings';
  static const String processing = '/processing';
  static const String player = '/player';
  static const String library = '/library';
  static const String settings = '/settings';
  
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case inputText:
        return MaterialPageRoute(builder: (_) => const TextInputScreen());
      case podcastSettings:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => PodcastSettingsScreen(
            title: args['title'] as String,
            content: args['content'] as String,
          ),
        );
      case processing:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => ProcessingScreen(
            title: args['title'] as String,
            content: args['content'] as String,
            speakerStyle: args['speakerStyle'],
            voiceGender: args['voiceGender'],
            detailLevel: args['detailLevel'],
          ),
        );
      case player:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => PlayerScreen(
            title: args['title'] as String,
            audioUrl: args['audioUrl'] as String,
            duration: args['duration'] as Duration,
            detailLevel: args['detailLevel'], // Optional: for speed
          ),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}