import 'package:flutter/material.dart';

/// Service de gestion du thème pour les écrans d'authentification
class AuthTheme {
  /// Couleurs principales
  static const Color primaryColor = Color(0xFF3F51B5);
  static const Color accentColor = Color(0xFFFF9800);
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color textColor = Color(0xFF333333);
  static const Color errorColor = Color(0xFFE53935);
  static const Color successColor = Color(0xFF4CAF50);
  
  /// Styles de texte
  static TextStyle get titleStyle => const TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: textColor,
  );
  
  static TextStyle get subtitleStyle => const TextStyle(
    fontSize: 16,
    color: Colors.black54,
  );
  
  static TextStyle get buttonTextStyle => const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );
  
  static TextStyle get linkStyle => TextStyle(
    fontSize: 14,
    color: primaryColor,
    fontWeight: FontWeight.w500,
  );
  
  /// Décorations pour les champs de saisie
  static InputDecoration inputDecoration({
    required String label,
    String? hint,
    Widget? suffix,
    Widget? prefix,
    String? errorText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      errorText: errorText,
      prefixIcon: prefix,
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: errorColor, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: errorColor, width: 2),
      ),
    );
  }
  
  /// Style pour les boutons principaux
  static ButtonStyle get primaryButtonStyle => ElevatedButton.styleFrom(
    backgroundColor: primaryColor,
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(vertical: 16),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    elevation: 2,
  );
  
  /// Style pour les boutons secondaires
  static ButtonStyle get secondaryButtonStyle => ElevatedButton.styleFrom(
    backgroundColor: Colors.white,
    foregroundColor: primaryColor,
    padding: const EdgeInsets.symmetric(vertical: 16),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: primaryColor),
    ),
    elevation: 0,
  );
  
  /// Style pour les boutons de texte
  static ButtonStyle get textButtonStyle => TextButton.styleFrom(
    foregroundColor: primaryColor,
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
  );
  
  /// Décoration pour les conteneurs
  static BoxDecoration get containerDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.05),
        blurRadius: 10,
        offset: const Offset(0, 5),
      ),
    ],
  );
  
  /// Style pour le slider de sélection
  static BoxDecoration sliderDecoration(bool isSelected) => BoxDecoration(
    color: isSelected ? primaryColor : Colors.white,
    borderRadius: BorderRadius.circular(24),
    boxShadow: isSelected
        ? [
            BoxShadow(
              color: primaryColor.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ]
        : null,
  );
  
  /// Style pour le texte du slider
  static TextStyle sliderTextStyle(bool isSelected) => TextStyle(
    fontSize: 14,
    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
    color: isSelected ? Colors.white : Colors.black54,
  );
}
