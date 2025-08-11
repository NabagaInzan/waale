import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:traning_app/pages/auth/login_screen.dart';
import 'package:traning_app/services/auth/auth_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Implémentation de l'interface d'authentification avec Supabase
class SupabaseAuthService implements AuthInterface {
  final supabase = Supabase.instance.client;
  
  /// Inscription avec email et mot de passe
  @override
  Future<String?> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
      );
      
      if (response.user != null) {
        // Stocker le mot de passe pour une utilisation ultérieure
        await _storeCredentials(email: email, password: password);
        return null; // Succès
      }
      return 'Une erreur inconnue est survenue';
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }
  
  /// Connexion avec email et mot de passe
  @override
  Future<String?> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (response.user != null) {
        // Stocker le mot de passe pour une utilisation ultérieure
        await _storeCredentials(email: email, password: password);
        return null; // Succès
      }
      return 'Email ou mot de passe invalide';
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }
  
  /// Inscription avec numéro de téléphone et mot de passe
  @override
  Future<String?> signUpWithPhone({
    required String phoneNumber,
    required String password,
  }) async {
    try {
      // Vérifier si le numéro existe déjà
      final existingUser = await supabase
          .from('users')
          .select()
          .eq('phone', phoneNumber)
          .maybeSingle();
          
      if (existingUser != null) {
        return 'Ce numéro de téléphone est déjà utilisé';
      }
      
      // Stocker le mot de passe pour l'associer après vérification OTP
      await _storeCredentials(phone: phoneNumber, password: password);
      
      // Envoyer l'OTP pour vérification
      return await sendOTP(phoneNumber: phoneNumber);
    } catch (e) {
      return e.toString();
    }
  }
  
  /// Connexion avec numéro de téléphone et mot de passe
  @override
  Future<String?> loginWithPhone({
    required String phoneNumber,
    required String password,
  }) async {
    try {
      // Vérifier si l'utilisateur existe et si le mot de passe correspond
      final user = await supabase
          .from('users')
          .select()
          .eq('phone', phoneNumber)
          .maybeSingle();
          
      if (user == null) {
        return 'Aucun compte associé à ce numéro';
      }
      
      // Vérifier le mot de passe (dans une vraie application, il faudrait utiliser un hash)
      if (user['password'] != password) {
        return 'Mot de passe incorrect';
      }
      
      // Stocker les informations de session
      await _storeCredentials(phone: phoneNumber, password: password);
      
      // Connexion réussie
      return null;
    } catch (e) {
      return e.toString();
    }
  }
  
  /// Envoi d'un code OTP à un numéro de téléphone
  @override
  Future<String?> sendOTP({
    required String phoneNumber,
  }) async {
    try {
      // Nettoyer et valider le numéro
      String cleanPhoneNumber = _cleanPhoneNumber(phoneNumber);
      
      if (!_isValidPhoneNumber(cleanPhoneNumber)) {
        return 'Numéro de téléphone invalide';
      }
      
      // Envoyer l'OTP via Supabase
      await supabase.auth.signInWithOtp(
        phone: cleanPhoneNumber,
      );
      
      return null; // Succès
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }
  
  /// Envoi d'un code OTP à un email
  @override
  Future<String?> sendEmailOTP({
    required String email,
  }) async {
    try {
      // Envoyer l'OTP via Supabase
      await supabase.auth.signInWithOtp(
        email: email,
      );
      
      return null; // Succès
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }
  
  /// Vérification d'un code OTP pour téléphone
  @override
  Future<String?> verifyPhoneOTP({
    required String phoneNumber,
    required String otp,
    bool isSignUp = false,
  }) async {
    try {
      // Vérifier l'OTP
      final response = await supabase.auth.verifyOTP(
        phone: phoneNumber,
        token: otp,
        type: isSignUp ? OtpType.sms : OtpType.sms,
      );
      
      if (response.user != null) {
        // Si c'est une inscription, créer l'utilisateur dans la table users
        if (isSignUp) {
          // Récupérer le mot de passe stocké temporairement
          final prefs = await SharedPreferences.getInstance();
          final password = prefs.getString('temp_password');
          
          if (password != null) {
            // Créer l'utilisateur dans la table users
            await supabase.from('users').insert({
              'id': response.user!.id,
              'phone': phoneNumber,
              'password': password, // Dans une vraie application, utiliser un hash
              'created_at': DateTime.now().toIso8601String(),
            });
            
            // Supprimer le mot de passe temporaire
            await prefs.remove('temp_password');
          }
        }
        
        return null; // Succès
      }
      
      return 'Échec de la vérification OTP';
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }
  
  /// Vérification d'un code OTP pour email
  @override
  Future<String?> verifyEmailOTP({
    required String email,
    required String otp,
    bool isSignUp = false,
  }) async {
    try {
      // Vérifier l'OTP
      final response = await supabase.auth.verifyOTP(
        email: email,
        token: otp,
        type: isSignUp ? OtpType.signup : OtpType.magiclink,
      );
      
      if (response.user != null) {
        return null; // Succès
      }
      
      return 'Échec de la vérification OTP';
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }
  
  /// Réinitialisation du mot de passe par email
  @override
  Future<String?> resetPasswordByEmail({
    required String email,
  }) async {
    try {
      await supabase.auth.resetPasswordForEmail(email);
      return null; // Succès
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }
  
  /// Réinitialisation du mot de passe par téléphone
  @override
  Future<String?> resetPasswordByPhone({
    required String phoneNumber,
  }) async {
    try {
      // Envoyer un OTP pour réinitialiser le mot de passe
      return await sendOTP(phoneNumber: phoneNumber);
    } catch (e) {
      return e.toString();
    }
  }
  
  /// Déconnexion
  @override
  Future<void> logout(BuildContext context) async {
    try {
      await supabase.auth.signOut();
      
      // Supprimer les informations de session
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('email');
      await prefs.remove('phone');
      await prefs.remove('password');
      
      if (!context.mounted) return;
      
      // Rediriger vers l'écran de connexion
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    } catch (e) {
      debugPrint("Erreur de déconnexion: $e");
    }
  }
  
  /// Vérification si l'utilisateur a une boutique
  @override
  Future<bool> hasStore() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return false;
      
      final storeData = await supabase
          .from('stores')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();
          
      return storeData != null;
    } catch (e) {
      debugPrint("Erreur lors de la vérification de la boutique: $e");
      return false;
    }
  }
  
  /// Connexion avec email et OTP
  @override
  Future<String?> loginWithEmailOTP({
    required String email,
    required String otp,
  }) async {
    try {
      // Vérifier l'OTP
      final response = await supabase.auth.verifyOTP(
        email: email,
        token: otp,
        type: OtpType.magiclink,
      );
      
      if (response.user != null) {
        return null; // Succès
      }
      
      return 'Échec de la connexion avec OTP';
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }
  
  /// Connexion avec téléphone et OTP
  @override
  Future<String?> loginWithPhoneOTP({
    required String phoneNumber,
    required String otp,
  }) async {
    try {
      // Vérifier l'OTP
      final response = await supabase.auth.verifyOTP(
        phone: phoneNumber,
        token: otp,
        type: OtpType.sms,
      );
      
      if (response.user != null) {
        return null; // Succès
      }
      
      return 'Échec de la connexion avec OTP';
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }
  
  /// Mise à jour du mot de passe avec email et OTP
  @override
  Future<String?> updatePasswordWithEmailOTP({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      // Vérifier d'abord l'OTP
      final verifyResponse = await supabase.auth.verifyOTP(
        email: email,
        token: otp,
        type: OtpType.recovery,
      );
      
      if (verifyResponse.user == null) {
        return 'Code de vérification invalide';
      }
      
      // Mettre à jour le mot de passe
      await supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      
      // Mettre à jour le mot de passe stocké
      await _storeCredentials(email: email, password: newPassword);
      
      return null; // Succès
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }
  
  /// Mise à jour du mot de passe avec téléphone et OTP
  @override
  Future<String?> updatePasswordWithPhoneOTP({
    required String phoneNumber,
    required String otp,
    required String newPassword,
  }) async {
    try {
      // Vérifier d'abord l'OTP
      final verifyResponse = await supabase.auth.verifyOTP(
        phone: phoneNumber,
        token: otp,
        type: OtpType.sms,
      );
      
      if (verifyResponse.user == null) {
        return 'Code de vérification invalide';
      }
      
      // Mettre à jour le mot de passe
      await supabase.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      
      // Mettre à jour le mot de passe stocké
      await _storeCredentials(phone: phoneNumber, password: newPassword);
      
      return null; // Succès
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }
  
  // Méthodes utilitaires privées
  
  /// Stocke les informations d'identification de l'utilisateur
  Future<void> _storeCredentials({
    String? email,
    String? phone,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    
    if (email != null) {
      await prefs.setString('email', email);
    }
    
    if (phone != null) {
      await prefs.setString('phone', phone);
    }
    
    await prefs.setString('password', password);
    
    // Pour une inscription avec téléphone, stocker temporairement le mot de passe
    if (phone != null && email == null) {
      await prefs.setString('temp_password', password);
    }
  }
  
  /// Nettoie et formate un numéro de téléphone
  String _cleanPhoneNumber(String phoneNumber) {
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
  
  /// Valide un numéro de téléphone
  bool _isValidPhoneNumber(String phoneNumber) {
    if (phoneNumber.isEmpty) return false;
    
    // Vérifier le format E.164: +[code pays][numéro d'abonné]
    // Longueur totale: entre 7 et 15 caractères (incluant le +)
    final RegExp e164Regex = RegExp(r'^\+[1-9][0-9]{6,14}$');
    
    final bool isValid = e164Regex.hasMatch(phoneNumber);
    
    // Validations spécifiques par pays
    if (phoneNumber.startsWith('+225')) {
      return _validateIvorianNumber(phoneNumber);
    } else if (phoneNumber.startsWith('+33')) {
      return _validateFrenchNumber(phoneNumber);
    } else if (phoneNumber.startsWith('+1')) {
      return _validateUSNumber(phoneNumber);
    }
    
    return isValid;
  }
  
  /// Valide un numéro de téléphone ivoirien
  bool _validateIvorianNumber(String phoneNumber) {
    // Format: +225XXXXXXXX (8 chiffres) ou +225XXXXXXXXXX (10 chiffres)
    final localNumber = phoneNumber.substring(4); // Enlever +225
    final bool validLength = (localNumber.length == 8 || localNumber.length == 10);
    
    return validLength && RegExp(r'^[0-9]+$').hasMatch(localNumber);
  }
  
  /// Valide un numéro de téléphone français
  bool _validateFrenchNumber(String phoneNumber) {
    // Format: +33XXXXXXXXX (9 chiffres après +33)
    final localNumber = phoneNumber.substring(3); // Enlever +33
    return localNumber.length == 9 && RegExp(r'^[1-9][0-9]{8}$').hasMatch(localNumber);
  }
  
  /// Valide un numéro de téléphone américain/canadien
  bool _validateUSNumber(String phoneNumber) {
    // Format: +1XXXXXXXXXX (10 chiffres après +1)
    final localNumber = phoneNumber.substring(2); // Enlever +1
    return localNumber.length == 10 && RegExp(r'^[2-9][0-9]{9}$').hasMatch(localNumber);
  }
}
