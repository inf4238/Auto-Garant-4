import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:provider/provider.dart';
import 'provider/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/car_detail_screen.dart';
import 'screens/admin_screen.dart';
import 'screens/forum_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/create_car_screen.dart'; // NEU

// Einstiegspunkt der App -> initialisiert Firebase und startet die App mit AuthProvider
void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // stellt sicher dass Flutter korrekt initialisiert ist
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform, // lädt die Firebase Konfiguration
  );
  runApp(
    ChangeNotifierProvider( // stellt AuthProvider zur Verfügung
      create: (_) => AuthProvider()..loadUser(), // lädt beim Start den aktuellen User (falls vorhanden)
      child: const MyApp(), // Root Widget der App
    ),
  );
}

// Haupt Widget der App in dem Theme und Navigation definiert werden
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'auto garant 4',

      // Helles Theme
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF326AA4), // kräftiges Blau
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFD2E7EF), // sehr helles Blau
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF326AA4),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          shadowColor: Colors.blueGrey,
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF326AA4),
          foregroundColor: Colors.white,
        ),
      ),

      // Dunkles Theme
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF64B5F6), // helleres Blau im Dark Mode
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0D1117),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF326AA4),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF161B22),
          shadowColor: Colors.black54,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF64B5F6),
          foregroundColor: Colors.black,
        ),
      ),

      // Verwendet automatisch helles oder dunkles Theme
      themeMode: ThemeMode.system,

      // Legt fest, welcher Screen beim Start der App zuerst angezeigt wird
      initialRoute: '/login',

      // Definiert die festen Routen die per Namen angesprungen werden können
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
        '/admin': (context) => const AdminScreen(),
        '/forum': (context) => const ForumScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/createCar': (context) => const CreateCarScreen(), // NEU
      },

      // Erzeugt dynamische Routen
      onGenerateRoute: (settings) {
        if (settings.name == '/carDetail') {
          final carId = settings.arguments as String;
          return MaterialPageRoute(
            builder: (context) => CarDetailScreen(carId: carId),
          );
        }
        return null;
      },
      // Entfernt das "DEBUG"-Banner oben rechts im App-Fenster
      debugShowCheckedModeBanner: false,
    );
  }
}
