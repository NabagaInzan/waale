import 'package:flutter/material.dart';

/// Interface définissant les méthodes d'authentification
abstract class AuthInterface {
  /// Inscription avec email et mot de passe
  Future<String?> signUpWithEmail({
    required String email,
    required String password,
  });
  
  /// Connexion avec email et mot de passe
  Future<String?> loginWithEmail({
    required String email,
    required String password,
  });
  
  /// Inscription avec numéro de téléphone et mot de passe
  Future<String?> signUpWithPhone({
    required String phoneNumber,
    required String password,
  });
  
  /// Connexion avec numéro de téléphone et mot de passe
  Future<String?> loginWithPhone({
    required String phoneNumber,
    required String password,
  });
  
  /// Envoi d'un code OTP à un numéro de téléphone
  Future<String?> sendOTP({
    required String phoneNumber,
  });
  
  /// Envoi d'un code OTP à un email
  Future<String?> sendEmailOTP({
    required String email,
  });
  
  /// Vérification d'un code OTP pour téléphone
  Future<String?> verifyPhoneOTP({
    required String phoneNumber,
    required String otp,
    bool isSignUp = false,
  });
  
  /// Vérification d'un code OTP pour email
  Future<String?> verifyEmailOTP({
    required String email,
    required String otp,
    bool isSignUp = false,
  });
  
  /// Réinitialisation du mot de passe par email
  Future<String?> resetPasswordByEmail({
    required String email,
  });
  
  /// Réinitialisation du mot de passe par téléphone
  Future<String?> resetPasswordByPhone({
    required String phoneNumber,
  });
  
  /// Connexion avec email et OTP
  Future<String?> loginWithEmailOTP({
    required String email,
    required String otp,
  });
  
  /// Connexion avec téléphone et OTP
  Future<String?> loginWithPhoneOTP({
    required String phoneNumber,
    required String otp,
  });
  
  /// Mise à jour du mot de passe avec email et OTP
  Future<String?> updatePasswordWithEmailOTP({
    required String email,
    required String otp,
    required String newPassword,
  });
  
  /// Mise à jour du mot de passe avec téléphone et OTP
  Future<String?> updatePasswordWithPhoneOTP({
    required String phoneNumber,
    required String otp,
    required String newPassword,
  });
  
  /// Déconnexion
  Future<void> logout(BuildContext context);
  
  /// Vérification si l'utilisateur a une boutique
  Future<bool> hasStore();
}
