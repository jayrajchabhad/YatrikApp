import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'data/hotel_repository.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'screens/main_container_screen.dart';
import 'screens/welcome_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const YatrikApp());
}

class YatrikApp extends StatelessWidget {
  const YatrikApp({super.key, this.authStateChanges, this.hotelRepository});

  final Stream<bool>? authStateChanges;
  final HotelRepository? hotelRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yatrik',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: _AppEntry(
        authStateChanges: authStateChanges,
        hotelRepository: hotelRepository,
      ),
    );
  }
}

class _AppEntry extends StatefulWidget {
  const _AppEntry({this.authStateChanges, this.hotelRepository});

  final Stream<bool>? authStateChanges;
  final HotelRepository? hotelRepository;

  @override
  State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  late final Stream<bool> _authStateChanges =
      widget.authStateChanges ??
      FirebaseAuth.instance.authStateChanges().map((user) => user != null);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: _authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not restore sign-in status: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!snapshot.data!) return const WelcomeScreen();

        return MainContainerScreen(
          hotelRepository:
              widget.hotelRepository ?? const FirestoreHotelRepository(),
        );
      },
    );
  }
}
