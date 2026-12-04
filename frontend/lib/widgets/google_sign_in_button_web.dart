
import 'package:flutter/material.dart';
import 'package:google_sign_in_web/web_only.dart' as google_web;

Widget buildGoogleButton({required bool darkMode}) {
  return Center(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth.clamp(180.0, 400.0).toDouble()
            : 400.0;

        return SizedBox(
          height: 44,
          width: width,
          child: google_web.renderButton(
            configuration: google_web.GSIButtonConfiguration(
              type: google_web.GSIButtonType.standard,
              theme: darkMode
                  ? google_web.GSIButtonTheme.filledBlack
                  : google_web.GSIButtonTheme.outline,
              size: google_web.GSIButtonSize.large,
              text: google_web.GSIButtonText.continueWith,
              shape: google_web.GSIButtonShape.pill,
              logoAlignment: google_web.GSIButtonLogoAlignment.center,
              minimumWidth: width,
              locale: 'ar',
            ),
          ),
        );
      },
    ),
  );
}
