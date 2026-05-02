// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'constants/app_theme.dart';
import 'providers/app_provider.dart';
import 'services/food_api_service.dart';
import 'services/local_storage_service.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Portrait mode lock
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Status bar & nav bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF1A1A1A),
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  // Initialize local storage
  final storage = await LocalStorageService.getInstance();

  runApp(StorivaFitApp(storage: storage));
}

class StorivaFitApp extends StatelessWidget {
  final LocalStorageService storage;

  const StorivaFitApp({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AppProvider(storage),
        ),
        Provider<FoodApiService>(
          create: (_) => FoodApiService(),
          dispose: (_, s) => s.dispose(),
        ),
      ],
      child: MaterialApp(
        title: 'Storiva Fit',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const _AppEntry(),
      ),
    );
  }
}

class _AppEntry extends StatefulWidget {
  const _AppEntry();

  @override
  State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  bool _initialized = false;
  bool _hasProfile = false;

  @override
  void initState() {
    super.initState();
    _checkProfile();
  }

  Future<void> _checkProfile() async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    final provider = context.read<AppProvider>();
    setState(() {
      _hasProfile = provider.hasProfile;
      _initialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) return const _SplashScreen();
    return _hasProfile ? const MainScreen() : const OnboardingScreen();
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0D0D0D),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('⚡', style: TextStyle(fontSize: 64)),
            SizedBox(height: 16),
            Text(
              'STORIVA FIT',
              style: TextStyle(
                color: Color(0xFF00FF88),
                fontSize: 30,
                fontWeight: FontWeight.w900,
                letterSpacing: 5,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Fuel Your Beast',
              style: TextStyle(
                color: Color(0xFF9E9E9E),
                fontSize: 14,
                letterSpacing: 2.5,
              ),
            ),
            SizedBox(height: 56),
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation(Color(0xFF00FF88)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
