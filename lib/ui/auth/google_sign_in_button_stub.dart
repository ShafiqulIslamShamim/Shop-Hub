import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Google Sign-In button for non-web platforms (Android / iOS).
Widget buildGoogleSignInButton({
  required bool loading,
  required Future<void> Function() onPressed,
  required void Function(GoogleSignInAccount account) onAccount,
}) {
  return FilledButton.icon(
    onPressed: loading ? null : onPressed,
    icon: loading
        ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const SizedBox(
            width: 24,
            height: 24,
            child: Center(
              child: Text(
                'G',
                style: TextStyle(
                  color: Color(0xFF4285F4),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
    label: Text(loading ? 'Connecting to Google…' : 'Continue with Google'),
  );
}
