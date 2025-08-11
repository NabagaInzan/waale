import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Service class for handling phone number authentication with OTP verification
///
/// This class provides methods for:
/// - Phone number validation
/// - Sending OTP codes
/// - Verifying OTP codes
/// - Signing in with phone number
class PhoneAuthService {
  final supabase = Supabase.instance.client;

  /// Validates if a phone number is in a proper E.164 format
  bool isValidPhoneNumber(String phoneNumber) {
    if (phoneNumber.isEmpty) return false;

    // Nettoyer le numéro en supprimant tous les caractères non numériques sauf le +
    String cleanPhoneNumber = phoneNumber.trim().replaceAll(
      RegExp(r'[^\+0-9]'),
      '',
    );

    // S'assurer qu'il n'y a qu'un seul + au début
    if (cleanPhoneNumber.startsWith('++')) {
      cleanPhoneNumber = cleanPhoneNumber.replaceFirst('++', '+');
    }

    if (!cleanPhoneNumber.startsWith('+')) {
      debugPrint('Le numéro doit commencer par +');
      return false;
    }

    // Vérifier le format E.164: +[code pays][numéro d'abonné]
    // Longueur totale: entre 7 et 15 caractères (incluant le +)
    final RegExp e164Regex = RegExp(r'^\+[1-9][0-9]{6,14}$');

    final bool isValid = e164Regex.hasMatch(cleanPhoneNumber);

    debugPrint('Validation du numéro: $phoneNumber');
    debugPrint('Numéro nettoyé: $cleanPhoneNumber');
    debugPrint('Est valide au format E.164: $isValid');

    // Validations spécifiques par pays
    if (cleanPhoneNumber.startsWith('+225')) {
      return _validateIvorianNumber(cleanPhoneNumber);
    } else if (cleanPhoneNumber.startsWith('+33')) {
      return _validateFrenchNumber(cleanPhoneNumber);
    } else if (cleanPhoneNumber.startsWith('+1')) {
      return _validateUSNumber(cleanPhoneNumber);
    }

    return isValid;
  }

  /// Valide un numéro de téléphone ivoirien
  bool _validateIvorianNumber(String phoneNumber) {
    // Format: +225XXXXXXXX (8 chiffres) ou +225XXXXXXXXXX (10 chiffres)
    final localNumber = phoneNumber.substring(4); // Enlever +225
    final bool validLength =
        (localNumber.length == 8 || localNumber.length == 10);

    debugPrint(
      'Numéro local Côte d\'Ivoire: $localNumber (longueur: ${localNumber.length})',
    );
    debugPrint('Est un numéro valide pour la Côte d\'Ivoire: $validLength');

    return validLength && RegExp(r'^[0-9]+$').hasMatch(localNumber);
  }

  /// Valide un numéro de téléphone français
  bool _validateFrenchNumber(String phoneNumber) {
    // Format: +33XXXXXXXXX (9 chiffres après +33)
    final localNumber = phoneNumber.substring(3); // Enlever +33
    return localNumber.length == 9 &&
        RegExp(r'^[1-9][0-9]{8}$').hasMatch(localNumber);
  }

  /// Valide un numéro de téléphone américain/canadien
  bool _validateUSNumber(String phoneNumber) {
    // Format: +1XXXXXXXXXX (10 chiffres après +1)
    final localNumber = phoneNumber.substring(2); // Enlever +1
    return localNumber.length == 10 &&
        RegExp(r'^[2-9][0-9]{9}$').hasMatch(localNumber);
  }

  /// Nettoie et formate un numéro de téléphone au format E.164
  String _cleanAndFormatPhoneNumber(String phoneNumber) {
    // Nettoyer le numéro en supprimant tous les caractères non numériques sauf le +
    String cleanPhoneNumber = phoneNumber.trim().replaceAll(
      RegExp(r'[^\+0-9]'),
      '',
    );

    // S'assurer qu'il n'y a qu'un seul + au début
    if (cleanPhoneNumber.startsWith('++')) {
      cleanPhoneNumber = cleanPhoneNumber.replaceFirst('++', '+');
    } else if (!cleanPhoneNumber.startsWith('+')) {
      cleanPhoneNumber = '+$cleanPhoneNumber';
    }

    return cleanPhoneNumber;
  }

  /// Sends an OTP code to the provided phone number
  /// Returns null if successful, or an error message if failed
  Future<String?> sendOTP({required String phoneNumber}) async {
    try {
      if (phoneNumber.isEmpty) {
        return 'Numéro de téléphone requis';
      }

      // Nettoyer et formater le numéro de téléphone
      final String cleanPhoneNumber = _cleanAndFormatPhoneNumber(phoneNumber);

      // Vérifier si le numéro est valide au format E.164
      if (!isValidPhoneNumber(cleanPhoneNumber)) {
        debugPrint('Numéro de téléphone invalide: $cleanPhoneNumber');
        return 'Numéro de téléphone invalide. Veuillez utiliser un format international valide.';
      }

      debugPrint('Validation réussie pour le numéro: $cleanPhoneNumber');
      debugPrint('Envoi de l\'OTP au numéro: $cleanPhoneNumber');

      // Envoyer l'OTP via Supabase
      await supabase.auth.signInWithOtp(phone: cleanPhoneNumber);

      debugPrint('OTP envoyé avec succès au numéro: $cleanPhoneNumber');
      return null; // Succès
    } on AuthException catch (e) {
      debugPrint('AuthException lors de l\'envoi d\'OTP: ${e.message}');
      return _getLocalizedErrorMessage(e.message);
    } catch (e) {
      debugPrint('Exception lors de l\'envoi d\'OTP: $e');
      return 'Erreur lors de l\'envoi du code. Veuillez réessayer.';
    }
  }

  /// Verifies the OTP code for the provided phone number
  /// Returns null on success or an error message on failure
  Future<String?> verifyOTP({
    required String phoneNumber,
    required String otpCode,
  }) async {
    try {
      if (phoneNumber.isEmpty) {
        return 'Numéro de téléphone requis';
      }

      if (otpCode.isEmpty || otpCode.length != 6) {
        return 'Code de vérification invalide. Le code doit contenir 6 chiffres.';
      }

      // Nettoyer et formater le numéro de téléphone
      final String cleanPhoneNumber = _cleanAndFormatPhoneNumber(phoneNumber);

      // Nettoyer le code OTP
      final String cleanOtpCode = otpCode.replaceAll(RegExp(r'[^0-9]'), '');

      debugPrint(
        'Vérification OTP pour le numéro: $cleanPhoneNumber avec le code: $cleanOtpCode',
      );

      // Verify the OTP via Supabase Auth
      final response = await supabase.auth.verifyOTP(
        phone: cleanPhoneNumber,
        token: cleanOtpCode,
        type: OtpType.sms,
      );

      // Check if the verification was successful
      if (response.session != null && response.user != null) {
        debugPrint(
          'Vérification OTP réussie, utilisateur: ${response.user?.id}',
        );
        return null;
      }

      debugPrint('Échec de la vérification OTP: Aucune session retournée');
      return 'Code de vérification incorrect. Veuillez réessayer.';
    } on AuthException catch (e) {
      debugPrint('AuthException lors de la vérification OTP: ${e.message}');
      return _getLocalizedErrorMessage(e.message);
    } catch (e) {
      debugPrint('Exception lors de la vérification OTP: $e');
      return 'Erreur lors de la vérification du code. Veuillez réessayer.';
    }
  }

  /// Signs up a new user with phone number
  /// This method combines sending OTP and verification in a single flow
  /// Returns null on success or an error message on failure
  Future<String?> signUpWithPhone({
    required String phoneNumber,
    required String otpCode,
  }) async {
    try {
      // Nettoyer et formater le numéro de téléphone
      final String cleanPhoneNumber = _cleanAndFormatPhoneNumber(phoneNumber);
      final String cleanOtpCode = otpCode.replaceAll(RegExp(r'[^0-9]'), '');

      debugPrint(
        'Inscription avec le numéro: $cleanPhoneNumber, OTP: $cleanOtpCode',
      );

      // Verify the OTP
      final response = await supabase.auth.verifyOTP(
        phone: cleanPhoneNumber,
        token: cleanOtpCode,
        type: OtpType.sms,
      );

      if (response.session != null && response.user != null) {
        debugPrint('Inscription réussie: ${response.user?.id}');
        return null;
      }

      debugPrint('Échec de l\'inscription: Aucune session retournée');
      return 'Échec de la vérification du téléphone';
    } on AuthException catch (e) {
      debugPrint('AuthException lors de l\'inscription: ${e.message}');
      return _getLocalizedErrorMessage(e.message);
    } catch (e) {
      debugPrint('Exception lors de l\'inscription: $e');
      return 'Erreur lors de l\'inscription. Veuillez réessayer.';
    }
  }

  /// Signs in a user with phone number
  /// This method is similar to signUpWithPhone but specifically for login flow
  /// Returns null on success or an error message on failure
  Future<String?> loginWithPhone({
    required String phoneNumber,
    required String otpCode,
  }) async {
    try {
      // Nettoyer et formater le numéro de téléphone
      final String cleanPhoneNumber = _cleanAndFormatPhoneNumber(phoneNumber);
      final String cleanOtpCode = otpCode.replaceAll(RegExp(r'[^0-9]'), '');

      debugPrint(
        'Connexion avec le numéro: $cleanPhoneNumber, OTP: $cleanOtpCode',
      );

      // Verify the OTP for sign in
      final response = await supabase.auth.verifyOTP(
        phone: cleanPhoneNumber,
        token: cleanOtpCode,
        type: OtpType.sms,
      );

      if (response.session != null && response.user != null) {
        debugPrint('Connexion réussie: ${response.user?.id}');
        return null;
      }

      debugPrint('Échec de la connexion: Aucune session retournée');
      return 'Échec de la vérification du téléphone';
    } on AuthException catch (e) {
      debugPrint('AuthException lors de la connexion: ${e.message}');
      return _getLocalizedErrorMessage(e.message);
    } catch (e) {
      debugPrint('Exception lors de la connexion: $e');
      return 'Erreur lors de la connexion. Veuillez réessayer.';
    }
  }

  /// Check if a user has a store in the database
  /// Returns true if the user has a store, false otherwise
  Future<bool> userHasStore(String userId) async {
    try {
      if (userId.isEmpty) {
        debugPrint('ID utilisateur vide lors de la vérification du magasin');
        return false;
      }

      final storeData = await supabase
          .from('stores')
          .select('id')
          .eq('user_id', userId)
          .maybeSingle();

      final hasStore = storeData != null;
      debugPrint(
        'L\'utilisateur $userId ${hasStore ? 'a' : 'n\'a pas'} de magasin',
      );

      return hasStore;
    } catch (e) {
      debugPrint(
        'Erreur lors de la vérification du magasin de l\'utilisateur: $e',
      );
      return false;
    }
  }

  /// Get current authenticated user
  User? getCurrentUser() {
    return supabase.auth.currentUser;
  }

  /// Sign out the current user
  Future<void> signOut() async {
    try {
      await supabase.auth.signOut();
      debugPrint('Utilisateur déconnecté avec succès');
    } catch (e) {
      debugPrint('Erreur lors de la déconnexion: $e');
    }
  }

  /// Traduit les messages d'erreur en français
  String _getLocalizedErrorMessage(String? errorMessage) {
    if (errorMessage == null) return 'Une erreur s\'est produite';

    final String lowerError = errorMessage.toLowerCase();

    if (lowerError.contains('invalid phone number')) {
      return 'Numéro de téléphone invalide';
    } else if (lowerError.contains('otp expired')) {
      return 'Le code de vérification a expiré. Demandez un nouveau code.';
    } else if (lowerError.contains('invalid otp') ||
        lowerError.contains('token has expired')) {
      return 'Code de vérification incorrect ou expiré';
    } else if (lowerError.contains('too many requests')) {
      return 'Trop de tentatives. Veuillez attendre avant de réessayer.';
    } else if (lowerError.contains('network') ||
        lowerError.contains('connection')) {
      return 'Problème de connexion. Vérifiez votre connexion internet.';
    } else if (lowerError.contains('rate limit')) {
      return 'Limite de tentatives atteinte. Veuillez attendre avant de réessayer.';
    }

    return errorMessage;
  }
}
