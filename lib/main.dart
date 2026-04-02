import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/dashboard/screens/splash_screen.dart';
import 'features/settings/providers/settings_provider.dart';
import 'core/services/biometric_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  runApp(
    const ProviderScope(
      child: ZenPocketApp(),
    ),
  );
}

class ZenPocketApp extends ConsumerStatefulWidget {
  const ZenPocketApp({super.key});

  @override
  ConsumerState<ZenPocketApp> createState() => _ZenPocketAppState();
}

class _ZenPocketAppState extends ConsumerState<ZenPocketApp> with WidgetsBindingObserver {
  final BiometricService _biometricService = BiometricService();
  bool _isLocked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    final settings = ref.read(settingsProvider);
    if (!settings.isBiometricEnabled) return;

    if (state == AppLifecycleState.paused) {
      setState(() => _isLocked = true);
    } else if (state == AppLifecycleState.resumed && _isLocked) {
      _authenticate();
    }
  }

  Future<void> _authenticate() async {
    bool authenticated = await _biometricService.authenticate();
    if (authenticated) {
      setState(() => _isLocked = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    
    // Dynamically update system UI overlay style when theme changes
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: settings.isDarkMode ? Brightness.light : Brightness.dark,
    ));

    return MaterialApp(
      title: 'ZenPocket',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) {
        return Stack(
          children: [
            if (child != null) child,
            if (_isLocked && settings.isBiometricEnabled)
              Material(
                color: settings.isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.lock_outline, size: 64, color: Colors.blue),
                      const SizedBox(height: 24),
                      Text(
                        'ZenPocket is Locked',
                        style: TextStyle(
                          fontSize: 20, 
                          color: settings.isDarkMode ? Colors.white : Colors.black87
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _authenticate,
                        child: const Text('Unlock with Biometrics'),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
      home: const SplashScreen(),
    );
  }
}
