import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:lottie/lottie.dart';
import 'package:traning_app/pages/auth/otp_verification_screen.dart';
import 'package:traning_app/pages/auth/unified_login_screen.dart';
import 'package:traning_app/services/auth/auth_interface.dart';
import 'package:traning_app/services/auth/supabase_auth_service.dart';
import 'package:traning_app/services/theme/auth_theme.dart';
import 'package:traning_app/widgets/auth_method_selector.dart';
import 'package:traning_app/widgets/snack_bar.dart';

class UnifiedSignupScreen extends StatefulWidget {
  const UnifiedSignupScreen({Key? key}) : super(key: key);

  @override
  State<UnifiedSignupScreen> createState() => _UnifiedSignupScreenState();
}

class _UnifiedSignupScreenState extends State<UnifiedSignupScreen>
    with SingleTickerProviderStateMixin {
  // Contrôleurs
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Service d'authentification
  final AuthInterface _authService = SupabaseAuthService();

  // Variables d'état
  bool _isLoading = false;
  bool _isPasswordHidden = true;
  bool _isConfirmPasswordHidden = true;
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
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _onPhoneNumberChanged(PhoneNumber phone) {
    setState(() {
      _completePhoneNumber = phone.completeNumber;
    });
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String? result;

      if (_isEmailMethod) {
        // Inscription par email
        result = await _authService.signUpWithEmail(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
        
        if (result == null) {
          // Envoyer un OTP pour vérification
          result = await _authService.sendEmailOTP(
            email: _emailController.text.trim(),
          );
          
          if (result == null && mounted) {
            // OTP envoyé avec succès, afficher un message
            showSnackBar(context, 'Un email de vérification a été envoyé à votre adresse email');
          }
        }
      } else {
        // Inscription par téléphone
        result = await _authService.signUpWithPhone(
          phoneNumber: _completePhoneNumber,
          password: _passwordController.text,
        );
        
        if (result == null && mounted) {
          // OTP envoyé avec succès, naviguer vers l'écran de vérification
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OtpVerificationScreen(
                phoneNumber: _completePhoneNumber,
                isSignUp: true,
              ),
            ),
          );
          return;
        }
      }

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (result != null) {
        // Échec de l'inscription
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
                  
                  // Animation et titre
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
                          'assets/animations/signup_animation.json',
                          repeat: true,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  Text(
                    'Créer un compte',
                    style: AuthTheme.titleStyle,
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Text(
                    'Inscrivez-vous pour commencer à utiliser l\'application',
                    style: AuthTheme.subtitleStyle,
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Sélecteur de méthode d'authentification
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
                  
                  const SizedBox(height: 16),
                  
                  // Champ mot de passe
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _isPasswordHidden,
                    decoration: AuthTheme.inputDecoration(
                      label: 'Mot de passe',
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
                  
                  const SizedBox(height: 24),
                  
                  // Bouton d'inscription
                  ElevatedButton(
                    onPressed: _isLoading ? null : _signup,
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
                      : const Text(
                          'S\'inscrire',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Lien vers la connexion
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Vous avez déjà un compte ?',
                        style: AuthTheme.subtitleStyle,
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const UnifiedLoginScreen(),
                            ),
                          );
                        },
                        style: AuthTheme.textButtonStyle,
                        child: Text(
                          'Se connecter',
                          style: AuthTheme.linkStyle,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Conditions d'utilisation
                  Text(
                    'En vous inscrivant, vous acceptez nos conditions d\'utilisation et notre politique de confidentialité',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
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
