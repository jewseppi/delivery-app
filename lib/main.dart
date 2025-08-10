import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:provider/provider.dart';

import 'blocs/auth/auth_bloc.dart';
import 'blocs/delivery/delivery_bloc.dart';
import 'screens/auth/login_screen.dart';
import 'screens/restaurant/restaurant_dashboard.dart';
import 'screens/driver/driver_dashboard.dart';
import 'utils/app_theme.dart';
import 'theme_provider.dart'; // Add this import

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final prefs = await SharedPreferences.getInstance();
  final dio = Dio();
  
  runApp(DeliveryApp(
    prefs: prefs,
    dio: dio,
  ));
}

class DeliveryApp extends StatelessWidget {
  final SharedPreferences prefs;
  final Dio dio;

  const DeliveryApp({
    super.key,
    required this.prefs,
    required this.dio,
  });

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiProvider(
          providers: [
            // Add ThemeProvider at the top level
            ChangeNotifierProvider(
              create: (context) => ThemeProvider(),
            ),
            // Your existing BLoC providers
            BlocProvider<AuthBloc>(
              create: (context) => AuthBloc(
                dio: dio,
                prefs: prefs,
              ),
            ),
            BlocProvider<DeliveryBloc>(
              create: (context) => DeliveryBloc(dio: dio),
            ),
          ],
          child: Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return MaterialApp(
                title: 'Delivery App',
                debugShowCheckedModeBanner: false,
                // Use themes from ThemeProvider
                theme: themeProvider.lightTheme,
                darkTheme: themeProvider.darkTheme,
                themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
                home: const AuthWrapper(),
              );
            },
          ),
        );
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        // Add theme toggle to authenticated screens
        Widget getScreenWithThemeToggle(Widget screen, String? role) {
          // Only add AppBar wrapper if the screen doesn't have its own AppBar
          if (role == 'restaurant' || role == 'driver') {
            // Let the screen handle its own AppBar with theme toggle
            return screen;
          } else {
            return Scaffold(
              appBar: AppBar(
                title: Text(_getScreenTitle(role)),
                actions: [
                  const ThemeToggle(),
                  const SizedBox(width: 8),
                ],
              ),
              body: screen,
            );
          }
        }

        switch (state.status) {
          case AuthStatus.authenticated:
            if (state.user?.role == 'restaurant') {
              return const RestaurantDashboard();
            } else if (state.user?.role == 'driver') {
              return const DriverDashboard();
            } else {
              return const LoginScreenWithTheme();
            }
          case AuthStatus.unauthenticated:
            return const LoginScreenWithTheme();
          case AuthStatus.loading:
          case AuthStatus.unknown:
          default:
            return getScreenWithThemeToggle(
              const Center(child: CircularProgressIndicator()),
              null,
            );
        }
      },
    );
  }

  String _getScreenTitle(String? role) {
    switch (role) {
      case 'restaurant':
        return 'Restaurant Dashboard';
      case 'driver':
        return 'Driver Dashboard';
      default:
        return 'Delivery App';
    }
  }
}

// Wrapper for login screen with theme toggle
class LoginScreenWithTheme extends StatelessWidget {
  const LoginScreenWithTheme({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
        actions: [
          const ThemeToggle(),
          const SizedBox(width: 8),
        ],
      ),
      body: const LoginScreen(),
    );
  }
}

// Simple theme toggle widget (create this in a separate file or keep it here)
class ThemeToggle extends StatelessWidget {
  const ThemeToggle({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return IconButton(
          onPressed: themeProvider.toggleTheme,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) {
              return RotationTransition(
                turns: animation,
                child: child,
              );
            },
            child: Icon(
              themeProvider.isDarkMode 
                  ? Icons.light_mode_rounded 
                  : Icons.dark_mode_rounded,
              key: ValueKey(themeProvider.isDarkMode),
              color: themeProvider.isDarkMode 
                  ? Colors.amber.shade300 
                  : Colors.indigo.shade600,
            ),
          ),
          tooltip: themeProvider.isDarkMode 
              ? 'Switch to Light Mode' 
              : 'Switch to Dark Mode',
        );
      },
    );
  }
}