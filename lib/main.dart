import 'dart:ui';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'app.dart';
import 'config/app_constants.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Google Sign-In must be initialized before any sign-in attempt.
  // On iOS the OAuth client id cannot be read from GoogleService-Info.plist
  // (this project uses Dart-side Firebase options), so pass it explicitly.
  await GoogleSignIn.instance.initialize(
    clientId: defaultTargetPlatform == TargetPlatform.iOS
        ? AppConstants.googleIosClientId
        : null,
    serverClientId: AppConstants.googleWebClientId,
  );

  // --- Crash reporting -----------------------------------------------------
  // Flutter framework errors (layout, build, etc.).
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  // Errors that happen outside the Flutter framework (e.g. in async gaps,
  // plugin callbacks or platform channels).
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  // --- Analytics -----------------------------------------------------------
  // Collection is on by default; set it explicitly so the intent is obvious
  // and easy to gate behind a flavor/flag if required.
  await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);

  runApp(const ProviderScope(child: MarketplaceApp()));
}
