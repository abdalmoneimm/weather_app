import 'package:flutter/material.dart';

/// The logo image plus the app name. Reused on the login screen.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 92,
    this.showTitle = true,
    this.onDark = false,
  });

  final double size;
  final bool showTitle;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Image.asset('assets/images/logo.png', height: size, width: size),
        if (showTitle) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            'Weather Now',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: onDark ? Colors.white : null,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Current weather and a 7-day forecast',
            style: theme.textTheme.bodySmall?.copyWith(
              color: onDark ? const Color(0xE6FFFFFF) : null,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
