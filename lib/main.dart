import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main_screen.dart';
import 'theme/app_theme.dart';
import 'repository/vehicle_repository.dart';
import 'repository/currency_repository.dart';
import 'repository/exchange_rate_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const GarageBookApp());
  ExchangeRateRepository.initialize();
}

class GarageBookApp extends StatelessWidget {
  const GarageBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GarageBook',
      theme: AppTheme.darkTheme,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasError) {
            return const Scaffold(
              body: Center(child: Text('Authentication unavailable')),
            );
          }

          final user = snapshot.data;

          if (user != null) {
            return GarageLoader(key: ValueKey(user.uid));
          }

          VehicleRepository.clear();

          return const LoginScreen();
        },
      ),
    );
  }
}

class GarageLoader extends StatefulWidget {
  const GarageLoader({super.key});

  @override
  State<GarageLoader> createState() => _GarageLoaderState();
}

class _GarageLoaderState extends State<GarageLoader> {
  late Future<void> _loading;

  @override
  void initState() {
    super.initState();
    _loading = Future.wait<void>([
      VehicleRepository.loadVehicles(),
      CurrencyRepository.loadCurrency(),
    ]);
  }

  void _retry() {
    setState(() {
      _loading = Future.wait<void>([
        VehicleRepository.loadVehicles(),
        CurrencyRepository.loadCurrency(),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _loading,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: Colors.amber)),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, size: 60, color: Colors.amber),
                    const SizedBox(height: 20),
                    const Text('Unable to load your garage'),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _retry,
                      child: const Text('Try Again'),
                    ),
                    TextButton(
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                      },
                      child: const Text('Sign Out'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return const MainScreen();
      },
    );
  }
}
