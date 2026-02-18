import 'package:flutter/material.dart';

class AppGradientTheme extends ThemeExtension<AppGradientTheme> {
  final Gradient primaryGradient;

  const AppGradientTheme({
    required this.primaryGradient,
  });

  @override
  AppGradientTheme copyWith({Gradient? primaryGradient}) {
    return AppGradientTheme(
      primaryGradient: primaryGradient ?? this.primaryGradient,
    );
  }

  @override
  AppGradientTheme lerp(ThemeExtension<AppGradientTheme>? other, double t) {
    if (other is! AppGradientTheme) return this;
    return AppGradientTheme(
      primaryGradient:
          Gradient.lerp(primaryGradient, other.primaryGradient, t)!,
    );
  }
}
