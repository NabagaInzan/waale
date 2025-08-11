import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:traning_app/pages/auth/unified_login_screen.dart';
import 'package:traning_app/services/auth/auth_interface.dart';
import 'package:traning_app/services/auth/supabase_auth_service.dart';
import 'package:traning_app/services/theme/auth_theme.dart';
import 'package:traning_app/widgets/snack_bar.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String? email;
  final String phoneNumber;
  final String otpCode;

  const ResetPasswordScreen({
    Key? key,
    this.email,
    this.phoneNumber = '',
    required this.otpCode,
  }) : super(key: key);

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen>
    with SingleTickerProviderStateMixin {
  // Contrôleurs
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Service d'authentification
  final AuthInterface _authService = SupabaseAuthService();

  // Variables d'état
  bool _isLoading = false;
  bool _isPasswordHidden = true;
  bool _isConfirmPasswordHidden = true;
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String? result;

      if (widget.email != null) {
        // Réinitialisation par email
        result = await _authService.updatePasswordWithEmailOTP(
          email: widget.email!,
          otp: widget.otpCode,
          newPassword: _passwordController.text,
        );
      } else {
        // Réinitialisation par téléphone
        result = await _authService.updatePasswordWithPhoneOTP(
          phoneNumber: widget.phoneNumber,
          otp: widget.otpCode,
          newPassword: _passwordController.text,
        );
      }

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (result == null) {
        // Réinitialisation réussie
        showSnackBar(context, 'Mot de passe réinitialisé avec succès');
        
        // Rediriger vers l'écran de connexion
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const UnifiedLoginScreen()),
          (route) => false,
        );
      } else {
        // Échec de la réinitialisation
        showSnackBar(context, result);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      showSnackBar(context, 'Une erreur est survenue: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Nouveau mot de passe',
          style: TextStyle(color: AuthTheme.textColor),
        ),
        iconTheme: IconThemeData(color: AuthTheme.textColor),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  
                  // Animation
                  Center(
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.5, end: 1.0).animate(
                        CurvedAnimation(
                          parent: _animController,
                          curve: Curves.elasticOut,
                        ),
                      ),
                      child: SizedBox(
                        height: 150,
                        child: Lottie.asset(
                          'assets/animations/reset_password_animation.json',
                          repeat: true,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  Text(
                    'Créer un nouveau mot de passe',
                    style: AuthTheme.titleStyle,
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Text(
                    'Votre code de vérification a été validé. Veuillez créer un nouveau mot de passe sécurisé.',
                    style: AuthTheme.subtitleStyle,
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Champ mot de passe
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _isPasswordHidden,
                    decoration: AuthTheme.inputDecoration(
                      label: 'Nouveau mot de passe',
                      prefix: const Icon(Icons.lock_outline),
                      suffix: IconButton(
                        icon: Icon(
                          _isPasswordHidden
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: Colors.grey,
                        ),
                        onPressed: () {
                          setState(() {
                            _isPasswordHidden = !_isPasswordHidden;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer un mot de passe';
                      }
                      
                      if (value.length < 6) {
                        return 'Le mot de passe doit contenir au moins 6 caractères';
                      }
                      
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Champ confirmation mot de passe
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _isConfirmPasswordHidden,
                    decoration: AuthTheme.inputDecoration(
                      label: 'Confirmer le mot de passe',
                      prefix: const Icon(Icons.lock_outline),
                      suffix: IconButton(
                        icon: Icon(
                          _isConfirmPasswordHidden
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: Colors.grey,
                        ),
                        onPressed: () {
                          setState(() {
                            _isConfirmPasswordHidden = !_isConfirmPasswordHidden;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez confirmer votre mot de passe';
                      }
                      
                      if (value != _passwordController.text) {
                        return 'Les mots de passe ne correspondent pas';
                      }
                      
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Conseils de sécurité
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.security, color: Colors.blue.shade800),
                            const SizedBox(width: 8),
                            Text(
                              'Conseils de sécurité',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '• Utilisez au moins 8 caractères\n'
                          '• Incluez des lettres majuscules et minuscules\n'
                          '• Ajoutez des chiffres et des symboles\n'
                          '• Évitez les informations personnelles',
                          style: TextStyle(color: Colors.blue.shade900),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Bouton de réinitialisation
                  ElevatedButton(
                    onPressed: _isLoading ? null : _resetPassword,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AuthTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Réinitialiser le mot de passe',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
