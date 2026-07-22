import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hadirin_mobile/core/api/api_client.dart';
import 'package:hadirin_mobile/core/theme/app_theme.dart';
import 'package:hadirin_mobile/features/auth/screens/login_screen.dart';
import 'package:hadirin_mobile/features/home/screens/home_screen.dart';
import 'package:hadirin_mobile/features/ijin/screens/daftar_ijin_screen.dart';
import 'package:hadirin_mobile/features/presensi/screens/camera_screen.dart';
import 'package:hadirin_mobile/features/profil/screens/profil_screen.dart';
import 'package:hadirin_mobile/features/rekap/screens/rekap_screen.dart';
import 'package:hadirin_mobile/features/splash/splash_screen.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  runApp(const ProviderScope(child: HadirinApp()));
}

class HadirinApp extends StatelessWidget {
  const HadirinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hadir.in',
      debugShowCheckedModeBanner: false,
      navigatorKey: rootNavigatorKey,
      theme: AppTheme.light,
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/rekap': (context) => const RekapScreen(),
        '/ijin': (context) => const DaftarIjinScreen(),
        '/profil': (context) => const ProfilScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/presensi/camera') {
          final mode = settings.arguments as String? ?? 'masuk';
          return MaterialPageRoute(
            builder: (context) => CameraScreen(mode: mode),
          );
        }
        return null;
      },
    );
  }
}
