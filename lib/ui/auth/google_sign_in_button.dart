/// Platform-aware Google Sign-In button.
///
/// On web the Google Identity Services SDK requires its own rendered button;
/// on Android/iOS a regular Flutter button starts the flow.
export 'google_sign_in_button_stub.dart'
    if (dart.library.html) 'google_sign_in_button_web.dart';
