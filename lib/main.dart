import 'package:flutter/material.dart';
import 'package:flutter_auth_app/providers/auth_provider.dart';
import 'package:flutter_auth_app/screens/edit_profile_screen.dart';
import 'package:flutter_auth_app/screens/home_screen.dart';
import 'package:flutter_auth_app/screens/languages_screen.dart';
import 'package:flutter_auth_app/screens/login_screen.dart';
import 'package:flutter_auth_app/screens/otp_screen.dart';
import 'package:flutter_auth_app/screens/profile_screen.dart';
import 'package:flutter_auth_app/screens/settings_screen.dart';
import 'package:flutter_auth_app/screens/signup_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


/// Entry point for the application.
///
/// The app uses Riverpod for state management. The root widget wraps
/// the material app in a [ProviderScope] so providers are available
/// throughout the widget tree.
void main() {
  runApp(const ProviderScope(child: MyApp()));
}

/// Top‑level widget for the application.
///
/// The [MyApp] widget listens to the authentication provider and
/// decides which screen to show based on the current user state.
class MyApp extends ConsumerWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    return MaterialApp(
      title: 'Auth App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      // Determine the initial screen based on authentication state. When
      // authenticated we show the HomeScreen which contains tabs for
      // profile, video chat, settings, etc. Otherwise we direct the user
      // to the login screen. A loading indicator is shown while
      // determining the authentication state.
      home: authState.when(
        data: (user) {
          if (user != null) {
            // If the user is logged in, navigate to the HomeScreen which
            // displays the profile summary and other tabs.
            return const HomeScreen();
          }
          // If no user is present, show the login screen.
          return const LoginScreen();
        },
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stack) => const LoginScreen(),
      ),
      routes: {
        LoginScreen.routeName: (_) => const LoginScreen(),
        SignupScreen.routeName: (_) => const SignupScreen(),
        OtpScreen.routeName: (_) => const OtpScreen(),
        // While ProfileScreen remains registered for backwards
        // compatibility, the HomeScreen is now the primary landing
        // page. EditProfileScreen and SettingsScreen are registered
        // here so they can be navigated to via named routes if
        // desired.
        ProfileScreen.routeName: (_) => const ProfileScreen(),
        HomeScreen.routeName: (_) => const HomeScreen(),
        EditProfileScreen.routeName: (_) => const EditProfileScreen(),
        SettingsScreen.routeName: (_) => const SettingsScreen(),
        LanguagesScreen.routeName: (_) => const LanguagesScreen(),
      },
    );
  }
}