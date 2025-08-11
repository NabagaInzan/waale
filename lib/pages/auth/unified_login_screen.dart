import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:lottie/lottie.dart';
import 'package:traning_app/pages/Home/hme_sreen.dart';
import 'package:traning_app/pages/auth/forgot_password_screen.dart';
import 'package:traning_app/pages/auth/otp_verification_screen.dart';
import 'package:traning_app/pages/auth/signup_pages.dart';
import 'package:traning_app/pages/auth/sub_user_login_screen.dart';
import 'package:traning_app/pages/store/store_setup_screen.dart';
import 'package:traning_app/services/auth/auth_interface.dart';
import 'package:traning_app/services/auth/supabase_auth_service.dart';
import 'package:traning_app/services/theme/auth_theme.dart';
import 'package:traning_app/widgets/auth_method_selector.dart';
import 'package:traning_app/widgets/snack_bar.dart';

class UnifiedLoginScreen extends StatefulWidget {
  const UnifiedLoginScreen({Key? key}) : super(key: key);

  @override
  State<UnifiedLoginScreen> createState() => _UnifiedLoginScreenState();
}

class _UnifiedLoginScreenState extends State<UnifiedLoginScreen>
    with SingleTickerProviderStateMixin {
  // Contrôleurs
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Service d'authentification
  final AuthInterface _authService = SupabaseAuthService();

  // Variables d'état
  bool _isLoading = false;
  bool _isPasswordHidden = true;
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
    _animController.dispose();
    super.dispose();
  }

  void _onPhoneNumberChanged(PhoneNumber phone) {
    setState(() {
      _completePhoneNumber = phone.completeNumber;
    });
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String? result;

      if (_isEmailMethod) {
        // Connexion par email
        result = await _authService.loginWithEmail(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      } else {
        // Connexion par téléphone
        if (_passwordController.text.isEmpty) {
          // Si pas de mot de passe, envoyer un OTP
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
                ),
              ),
            );
            return;
          }
        } else {
          // Si mot de passe fourni, essayer de se connecter directement
          result = await _authService.loginWithPhone(
            phoneNumber: _completePhoneNumber,
            password: _passwordController.text,
          );
        }
      }

      if (!mounted) return;

      setState(() => _isLoading = false);

      if (result == null) {
        // Connexion réussie
        showSnackBar(context, 'Connexion réussie');

        // Vérifier si l'utilisateur a une boutique
        final hasStore = await _authService.hasStore();

        if (!mounted) return;

        if (hasStore) {
          // Naviguer vers l'écran d'accueil
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        } else {
          // Naviguer vers l'écran de configuration de la boutique
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const StoreSetupScreen(storeCode: '')),
          );
        }
      } else {
        // Échec de la connexion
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
                          'assets/animations/login_animation.json',
                          repeat: true,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  Text(
                    'Connexion',
                    style: AuthTheme.titleStyle,
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Text(
                    'Bienvenue ! Connectez-vous pour continuer',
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
                      // Le mot de passe est optionnel pour la connexion par téléphone (OTP)
                      if (!_isEmailMethod && value!.isEmpty) {
                        return null;
                      }
                      
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer votre mot de passe';
                      }
                      
                      if (value.length < 6) {
                        return 'Le mot de passe doit contenir au moins 6 caractères';
                      }
                      
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Lien mot de passe oublié
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ForgotPasswordScreen(),
                          ),
                        );
                      },
                      style: AuthTheme.textButtonStyle,
                      child: Text(
                        'Mot de passe oublié ?',
                        style: AuthTheme.linkStyle,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Bouton de connexion
                  ElevatedButton(
                    onPressed: _isLoading ? null : _login,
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
                          (!_isEmailMethod && _passwordController.text.isEmpty)
                            ? 'Recevoir un code OTP'
                            : 'Se connecter',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Lien vers l'inscription
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Vous n\'avez pas de compte ?',
                        style: AuthTheme.subtitleStyle,
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SignupScreen(),
                            ),
                          );
                        },
                        style: AuthTheme.textButtonStyle,
                        child: Text(
                          'S\'inscrire',
                          style: AuthTheme.linkStyle,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Séparateur
                  Row(
                    children: [
                      Expanded(child: Divider(color: Colors.grey.shade400)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'OU',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: Colors.grey.shade400)),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Bouton pour les mini-utilisateurs
                  OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SubUserLoginScreen(storeCode: ''),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AuthTheme.primaryColor),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Connexion mini-utilisateur',
                      style: TextStyle(
                        color: AuthTheme.primaryColor,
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
