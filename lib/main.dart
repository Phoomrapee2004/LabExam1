import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/routine_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'screens/add_routine_screen.dart';
import 'screens/routine_detail_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/edit_routine_screen.dart';

void main() {
  runApp(const RoutineApp());
}

class RoutineApp extends StatelessWidget {
  const RoutineApp({super.key});

  @override
  Widget build(BuildContext context) {
    final lightPrimary = const Color(0xFF4A7BD4);
    final lightBackground = const Color(0xFFF3F6FB);

    final darkPrimary = const Color(0xFF88B0FF);
    final darkBackground = const Color(0xFF0B1220);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => RoutineProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) {
          return MaterialApp(
            title: 'Routine Manager',
            debugShowCheckedModeBanner: false,
            initialRoute: '/onboarding',
            themeMode: theme.isDark ? ThemeMode.dark : ThemeMode.light,
            theme: ThemeData(
              brightness: Brightness.light,
              primaryColor: lightPrimary,
              colorScheme: ColorScheme.light(primary: lightPrimary),
              scaffoldBackgroundColor: lightBackground,
              appBarTheme: AppBarTheme(backgroundColor: Colors.white, foregroundColor: Colors.black87, elevation: 1),
            ),
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              primaryColor: darkPrimary,
              colorScheme: ColorScheme.dark(primary: darkPrimary),
              scaffoldBackgroundColor: darkBackground,
              appBarTheme: AppBarTheme(backgroundColor: Colors.grey[900], foregroundColor: Colors.white, elevation: 1),
            ),
            routes: {
              '/': (context) => const HomeScreen(),
              '/add': (context) => const AddRoutineScreen(),
              '/login': (context) => const LoginScreen(),
              '/register': (context) => const RegisterScreen(),
              '/onboarding': (context) => const OnboardingScreen(),
              EditRoutineScreen.routeName: (context) {
                final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
                final id = args?['id'] as String? ?? '';
                return EditRoutineScreen(id: id);
              },
            },
            onGenerateRoute: (settings) {
              // Protect certain routes; require login
              final auth = Provider.of<AuthProvider>(context, listen: false);
              final protected = ['/', '/add', RoutineDetailScreen.routeName];
              if (protected.contains(settings.name) && !auth.isLoggedIn) {
                return MaterialPageRoute(builder: (_) => const LoginScreen());
              }

              if (settings.name == RoutineDetailScreen.routeName) {
                final args = settings.arguments as Map<String, dynamic>;
                return MaterialPageRoute(builder: (_) => RoutineDetailScreen(id: args['id'] as String));
              }
              return null;
            },
          );
        },
      ),
    );
  }
} // AI-ASSISTED : เรื่องการออกแบบโค้ด