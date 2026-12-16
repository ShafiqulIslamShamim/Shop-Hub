import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_web/web_only.dart' as gis_web;

StreamSubscription<GoogleSignInAuthenticationEvent>? _googleAuthSubscription;

/// Web must use the button rendered by the GIS SDK; the result arrives through
/// [GoogleSignIn.authenticationEvents] rather than a button callback.
Widget buildGoogleSignInButton({
  required bool loading,
  required Future<void> Function() onPressed,
  required void Function(GoogleSignInAccount account) onAccount,
}) {
  _googleAuthSubscription ??= GoogleSignIn.instance.authenticationEvents.listen(
    (event) {
      if (event is GoogleSignInAuthenticationEventSignIn) {
        onAccount(event.user);
      }
    },
  );
  return gis_web.renderButton(
    configuration: gis_web.GSIButtonConfiguration(
      type: gis_web.GSIButtonType.standard,
      theme: gis_web.GSIButtonTheme.filledBlue,
      size: gis_web.GSIButtonSize.large,
      text: gis_web.GSIButtonText.continueWith,
      shape: gis_web.GSIButtonShape.pill,
      minimumWidth: 320,
    ),
  );
}
