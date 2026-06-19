import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'utils/constants.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/habits_screen.dart';
import 'screens/appointments_screen.dart';
import 'screens/medications_screen.dart';

void main() async {
  // Initialisation Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // Orientation portrait uniquement
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialiser les dates en français
  await initializeDateFormatting('fr_FR', null);

  // Initialiser le service de notifications
  await NotificationService.instance.initialize();

  // Planifier le rappel quotidien des habitudes (20h)
  // await NotificationService.instance.scheduleDailyHabitReminder(hour: 20);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthService(),
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,

        // Theme
        theme: ThemeData(
          // Couleurs
          primaryColor: AppColors.primaryTeal,
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primaryTeal,
            primary: AppColors.primaryTeal,
            secondary: AppColors.secondaryTeal,
            error: AppColors.errorRed,
          ),

          // AppBar
          appBarTheme: const AppBarTheme(
            elevation: 0,
            centerTitle: true,
            backgroundColor: AppColors.primaryTeal,
            foregroundColor: Colors.white,
            systemOverlayStyle: SystemUiOverlayStyle.light,
          ),

          // Cards
          cardTheme: CardThemeData(
            elevation: AppSizes.cardElevation,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.cardRadius),
            ),
          ),

          // Boutons
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryTeal,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, AppSizes.buttonHeight),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
              ),
              elevation: AppSizes.elevationMedium,
            ),
          ),

          // TextFormField
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
              borderSide: const BorderSide(color: AppColors.primaryTeal, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
              borderSide: const BorderSide(color: AppColors.errorRed),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingMedium,
              vertical: AppSizes.paddingMedium,
            ),
          ),

          // FloatingActionButton
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: AppColors.primaryTeal,
            foregroundColor: Colors.white,
          ),

          // BottomNavigationBar
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            selectedItemColor: AppColors.primaryTeal,
            unselectedItemColor: Colors.grey,
            type: BottomNavigationBarType.fixed,
            elevation: 8,
          ),

          // Fonts
          fontFamily: 'Roboto',
          textTheme: const TextTheme(
            headlineLarge: TextStyle(
              fontSize: AppSizes.fontSizeHeadlineLarge,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            headlineMedium: TextStyle(
              fontSize: AppSizes.fontSizeHeadline,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            titleLarge: TextStyle(
              fontSize: AppSizes.fontSizeTitleLarge,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            bodyLarge: TextStyle(
              fontSize: AppSizes.fontSizeBodyLarge,
              color: AppColors.textPrimary,
            ),
            bodyMedium: TextStyle(
              fontSize: AppSizes.fontSizeBody,
              color: AppColors.textSecondary,
            ),
          ),

          // Autres
          scaffoldBackgroundColor: AppColors.surfaceLight,
          useMaterial3: true,
        ),

        // Page d'accueil avec auto-login
        home: const AuthWrapper(),

        // Routes nommées
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/home': (context) => const HomeScreen(),
          '/habits': (context) => const HabitsScreen(),
          '/appointments': (context) => const AppointmentsScreen(),
          '/medications': (context) => const MedicationsScreen(),
        },
      ),
    );
  }
}

/// Widget qui gère l'authentification automatique
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await Future.delayed(const Duration(milliseconds: 500)); // Petit délai pour le splash
    await authService.tryAutoLogin();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, _) {
        // Pendant le chargement initial
        if (authService.isLoading) {
          return const SplashScreen();
        }

        // Si connecté → Home
        if (authService.isAuthenticated) {
          return const HomeScreen();
        }

        // Sinon → Login
        return const LoginScreen();
      },
    );
  }
}

/// Écran de chargement (Splash)
class SplashScreen extends StatelessWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              Container(
                padding: const EdgeInsets.all(AppSizes.paddingLarge),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.favorite,
                  size: 80,
                  color: AppColors.primaryTeal,
                ),
              ),
              const SizedBox(height: AppSizes.paddingLarge),

              // Nom de l'app
              const Text(
                AppStrings.appName,
                style: TextStyle(
                  fontSize: AppSizes.fontSizeHeadlineLarge,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: AppSizes.paddingSmall),

              // Slogan
              const Text(
                'Votre compagnon santé quotidien',
                style: TextStyle(
                  fontSize: AppSizes.fontSizeBodyLarge,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: AppSizes.paddingXLarge),

              // Loading indicator
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                strokeWidth: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}