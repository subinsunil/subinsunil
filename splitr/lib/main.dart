import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

// Features
import 'package:splitr/src/auth/auth_screen.dart';
import 'package:splitr/src/home/home_screen.dart';
import 'package:splitr/src/groups/group_detail_screen.dart';
import 'package:splitr/src/expenses/add_expense_screen.dart';
import 'package:splitr/src/settle/settle_up_screen.dart';
import 'package:splitr/src/stats/stats_screen.dart';

class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier() {
    fb_auth.FirebaseAuth.instance.authStateChanges().listen(
      (_) => notifyListeners(),
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initializeFirebaseFromAsset();
  runApp(const ProviderScope(child: SplitrApp()));
}

class SplitrApp extends ConsumerWidget {
  const SplitrApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = _createRouter();
    final baseTextTheme = GoogleFonts.interTextTheme();
    return MaterialApp.router(
      title: 'Splitr',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
        textTheme: baseTextTheme,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
          brightness: Brightness.dark,
        ),
        textTheme: baseTextTheme,
      ),
      routerConfig: router,
    );
  }
}

GoRouter _createRouter() {
  return GoRouter(
    initialLocation: '/',
    // Custom refresh to update router when auth state changes
    refreshListenable: _AuthRefreshNotifier(),
    redirect: (context, state) {
      final isLoggedIn = fb_auth.FirebaseAuth.instance.currentUser != null;
      final goingToAuth = state.matchedLocation == '/auth';
      if (!isLoggedIn) {
        return goingToAuth ? null : '/auth';
      }
      if (goingToAuth) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/auth', builder: (context, state) => const AuthScreen()),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'group/:groupId',
            builder: (context, state) {
              final groupId = state.pathParameters['groupId']!;
              return GroupDetailScreen(groupId: groupId);
            },
            routes: [
              GoRoute(
                path: 'add',
                builder: (context, state) {
                  final groupId = state.pathParameters['groupId']!;
                  return AddExpenseScreen(groupId: groupId);
                },
              ),
              GoRoute(
                path: 'settle',
                builder: (context, state) {
                  final groupId = state.pathParameters['groupId']!;
                  return SettleUpScreen(groupId: groupId);
                },
              ),
              GoRoute(
                path: 'stats',
                builder: (context, state) {
                  final groupId = state.pathParameters['groupId']!;
                  return StatsScreen(groupId: groupId);
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

Future<void> _initializeFirebaseFromAsset() async {
  // Read the firebase_config.json bundled as an asset
  final jsonString = await rootBundle.loadString('assets/firebase_config.json');
  final Map<String, dynamic> map =
      json.decode(jsonString) as Map<String, dynamic>;

  final options = FirebaseOptions(
    apiKey: map['apiKey'] as String,
    appId: map['appId'] as String,
    projectId: map['projectId'] as String,
    messagingSenderId: map['messagingSenderId'] as String,
    storageBucket: (map['storageBucket'] as String?),
    authDomain: kIsWeb ? (map['authDomain'] as String?) : null,
    iosBundleId: defaultTargetPlatform == TargetPlatform.iOS
        ? (map['iosBundleId'] as String?)
        : null,
    androidClientId: defaultTargetPlatform == TargetPlatform.android
        ? (map['androidPackageName'] as String?)
        : null,
  );

  await Firebase.initializeApp(options: options);
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );
}
