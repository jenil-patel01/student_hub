import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

class AppTheme {
	static ThemeData get dark {
		final base = ThemeData.dark(useMaterial3: true);
		final textTheme = GoogleFonts.spaceGroteskTextTheme(base.textTheme).apply(
			bodyColor: AppColors.textPrimary,
			displayColor: AppColors.textPrimary,
		);

		return base.copyWith(
			scaffoldBackgroundColor: AppColors.background,
			textTheme: textTheme,
			colorScheme: base.colorScheme.copyWith(
				primary: AppColors.primaryEnd,
				secondary: AppColors.accent,
				error: AppColors.danger,
				surface: AppColors.cardSurface,
			),
			appBarTheme: const AppBarTheme(
				elevation: 0,
				centerTitle: true,
				backgroundColor: Colors.transparent,
				foregroundColor: AppColors.textPrimary,
			),
			cardColor: AppColors.cardSurface.withValues(alpha: 0.75),
			inputDecorationTheme: InputDecorationTheme(
				filled: true,
				fillColor: Colors.white.withValues(alpha: 0.05),
				labelStyle: const TextStyle(color: AppColors.textSecondary),
				hintStyle: const TextStyle(color: AppColors.textSecondary),
				prefixIconColor: AppColors.textSecondary,
				border: OutlineInputBorder(
					borderRadius: BorderRadius.circular(18),
					borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
				),
				enabledBorder: OutlineInputBorder(
					borderRadius: BorderRadius.circular(18),
					borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
				),
				focusedBorder: OutlineInputBorder(
					borderRadius: BorderRadius.circular(18),
					borderSide: const BorderSide(color: AppColors.primaryEnd, width: 1.4),
				),
			),
		);
	}
}
