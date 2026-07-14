import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'config/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/team_provider.dart';
import 'providers/review_provider.dart';
import 'providers/favorite_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/agent_register_screen.dart';
import 'screens/auth/role_selection_screen.dart';
import 'screens/client/client_home_screen.dart';
import 'screens/client/client_book_screen.dart';
import 'screens/client/client_bookings_screen.dart';
import 'screens/agent/agent_home_screen.dart';
import 'screens/agent/agent_booking_detail_screen.dart';
import 'screens/agent/agent_schedule_screen.dart';
import 'screens/agent/agent_earnings_screen.dart';
import 'screens/agent/agent_profile_screen.dart';
import 'screens/common/map_screen.dart';
import 'screens/common/reviews_screen.dart';
import 'screens/client/client_profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MenageDzApp());
}

class MenageDzApp extends StatelessWidget {
  const MenageDzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => TeamProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
      ],
      child: MaterialApp(
        title: 'MenageDz',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/onboarding': (context) => const OnboardingScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/register_client': (context) => const RegisterScreen(),
          '/register_agent': (context) => const AgentRegisterScreen(),
          '/role_selection': (context) => const RoleSelectionScreen(),
          '/client_home': (context) => const ClientHomeScreen(),
          '/client_bookings': (context) => const ClientBookingsScreen(),
          '/agent_home': (context) => const AgentHomeScreen(),
          '/agent_schedule': (context) => const AgentScheduleScreen(),
          '/agent_earnings': (context) => const AgentEarningsScreen(),
          '/agent_profile': (context) => const AgentProfileScreen(),
          '/map': (context) => const MapScreen(),
          '/client_profile': (context) => const ClientProfileScreen(),
        },
      ),
    );
  }
}
