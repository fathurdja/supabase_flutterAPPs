import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:provider/provider.dart';
import 'providers/auth_providers.dart';
import 'providers/budget_providers.dart';
import 'providers/savings_provider.dart';
import 'providers/settings_providers.dart';
import 'providers/theme_provider.dart';
import 'providers/transaction_providers.dart';
import 'providers/user_provider.dart';
import 'providers/report_provider.dart';
import 'ui/screens/splash_screen.dart';
import 'ui/screens/login_screen.dart';
import 'ui/screens/register_screen.dart';
import 'ui/screens/bottom_nav_screen.dart';

// === Notifikasi background ===
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("📩 Notifikasi background: ${message.messageId}");
}

// === Notifikasi lokal ===
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

bool notificationsEnabledGlobally = true;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Init Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Setup FCM background handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Cek koneksi internet
  final connectivity = await Connectivity().checkConnectivity();
  final isOnline = connectivity != ConnectivityResult.none;

  if (isOnline) {
    try {
      await Supabase.initialize(
        url: 'https://gscpznvipcwbuirienjh.supabase.co',
        anonKey:
            'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImdzY3B6bnZpcGN3YnVpcmllbmpoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTkzNzg5MDUsImV4cCI6MjA3NDk1NDkwNX0.ZTK5Z_PR0NpsApXjCQ709j_MaBYM-MZZX6YEwYPpyCE',
      );
      print("✅ Supabase initialized successfully");
    } catch (e) {
      print("⚠️ Supabase init failed: $e (offline fallback mode)");
    }
  } else {
    print("📴 Offline mode: Supabase skipped");
  }

  // Request izin notifikasi
  await _requestNotificationPermission();

  // Init notifikasi lokal
  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
  );
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  // Handle notifikasi foreground
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    if (!notificationsEnabledGlobally) return;
    final notification = message.notification;
    if (notification != null) {
      _showLocalNotification(notification.title, notification.body);
    }
  });

  runApp(const FinTrackApp());
}

Future<void> _requestNotificationPermission() async {
  final settings = await FirebaseMessaging.instance.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );
  print("🔔 User granted permission: ${settings.authorizationStatus}");
}

Future<void> _showLocalNotification(String? title, String? body) async {
  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'default_channel',
    'General Notifications',
    channelDescription: 'This channel is used for general notifications',
    importance: Importance.max,
    priority: Priority.high,
  );
  const NotificationDetails platformDetails = NotificationDetails(
    android: androidDetails,
  );

  await flutterLocalNotificationsPlugin.show(
    0,
    title ?? 'No Title',
    body ?? 'No Body',
    platformDetails,
  );
}

class FinTrackApp extends StatelessWidget {
  const FinTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(create: (_) => BudgetProvider()),
        ChangeNotifierProvider(create: (_) => ReportProvider()),
        ChangeNotifierProvider(create: (_) => SavingsTargetProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: Consumer2<ThemeProvider, SettingsProvider>(
        builder: (context, themeProvider, settingsProvider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'FinTrack',
            theme: themeProvider.themeData,
            locale: settingsProvider.appLocale,
            supportedLocales: const [Locale('id'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const SplashScreen(),
            routes: {
              '/home': (_) => const BottomNavScreen(),
              '/login': (_) => const LoginScreen(),
              '/register': (_) => const RegisterScreen(),
            },
          );
        },
      ),
    );
  }
}
