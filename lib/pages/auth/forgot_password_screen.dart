import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:lottie/lottie.dart';
import 'package:traning_app/pages/auth/otp_verification_screen.dart';
import 'package:traning_app/services/auth/auth_interface.dart';
import 'package:traning_app/services/auth/supabase_auth_service.dart';
import 'package:traning_app/services/theme/auth_theme.dart';
import 'package:traning_app/widgets/auth_method_selector.dart';
import 'package:traning_app/widgets/snack_bar.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with SingleTickerProviderStateMixin {
  // Contrôleurs
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Service d'authentification
  final AuthInterface _authService = SupabaseAuthService();

  // Variables d'état
  bool _isLoading = false;
  bool _isEmailMethod = true;
  String _completePhoneNumber = '';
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
    _emailController.dispose();
    _phoneController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _onPhoneNumberChanged(PhoneNumber phone) {
    setState(() {
      _completePhoneNumber = phone.completeNumber;
    });
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String? result;

      if (_isEmailMethod) {
        // Réinitialisation par email
        result = await _authService.resetPasswordByEmail(
          email: _emailController.text.trim(),
        );
        
        if (result == null && mounted) {
          showSnackBar(
            context,
            'Un email de réinitialisation a été envoyé à votre adresse email',
          );
        }
      } else {
        // Réinitialisation par téléphone
        result = await _authService.sendOTP(
          phoneNumber: _completePhoneNumber,
        );
        
        if (result == null && mounted) {
          // OTP envoyé avec succès, naviguer vers l'écran de vérification
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OtpVerificationScreen(
                phoneNumber: _completePhoneNumber,
                isSignUp: false,
                isPasswordReset: true,
              ),
            ),
          );
          return;
        }
      }

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (result != null) {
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AuthTheme.textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Mot de passe oublié',
          style: TextStyle(color: AuthTheme.textColor),
        ),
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
                          'assets/animations/forgot_password_animation.json',
                          repeat: true,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  Text(
                    'Réinitialiser votre mot de passe',
                    style: AuthTheme.titleStyle,
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Text(
                    _isEmailMethod
                        ? 'Entrez votre adresse email pour recevoir un lien de réinitialisation'
                        : 'Entrez votre numéro de téléphone pour recevoir un code de vérification',
                    style: AuthTheme.subtitleStyle,
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Sélecteur de méthode de réinitialisation
                  AuthMethodSelector(
                    isEmailSelected: _isEmailMethod,
                    onSelectionChanged: (isEmail) {
                      setState(() {
                        _isEmailMethod = isEmail;
                      });
                    },
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Champ Email ou Téléphone selon la méthode sélectionnée
                  if (_isEmailMethod)
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: AuthTheme.inputDecoration(
                        label: 'Email',
                        prefix: const Icon(Icons.email_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez entrer votre email';
                        }
                        
                        final RegExp emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");
                        if (!emailRegex.hasMatch(value)) {
                          return 'Veuillez entrer un email valide';
                        }
                        
                        return null;
                      },
                    )
                  else
                    IntlPhoneField(
                      controller: _phoneController,
                      decoration: AuthTheme.inputDecoration(
                        label: 'Numéro de téléphone',
                      ),
                      initialCountryCode: 'CI',
                      onChanged: _onPhoneNumberChanged,
                      validator: (phone) {
                        if (phone == null || phone.completeNumber.isEmpty) {
                          return 'Veuillez entrer votre numéro de téléphone';
                        }
                        return null;
                      },
                    ),
                  
                  const SizedBox(height: 32),
                  
                  // Note sur les numéros ivoiriens
                  if (!_isEmailMethod)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.amber.shade800),
                              const SizedBox(width: 8),
                              Text(
                                'Note importante',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber.shade800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Pour les numéros ivoiriens (+225), assurez-vous d\'utiliser un format à 8 ou 10 chiffres après le code pays.',
                            style: TextStyle(color: Colors.amber.shade900),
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
                      minimumSize: const Size(double.infinity, 50),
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
                      : Text(
                          _isEmailMethod
                            ? 'Envoyer le lien de réinitialisation'
                            : 'Envoyer le code de vérification',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Retour à la connexion
                  Center(
                    child: TextButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, size: 16),
                      label: const Text('Retour à la connexion'),
                      style: AuthTheme.textButtonStyle,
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
