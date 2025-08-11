import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:traning_app/pages/Home/hme_sreen.dart';
import 'package:traning_app/pages/auth/reset_password_screen.dart';
import 'package:traning_app/pages/store/store_setup_screen.dart';
import 'package:traning_app/services/auth/auth_interface.dart';
import 'package:traning_app/services/auth/supabase_auth_service.dart';
import 'package:traning_app/services/theme/auth_theme.dart';
import 'package:traning_app/widgets/snack_bar.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String phoneNumber;
  final String? email;
  final bool isSignUp;
  final bool isPasswordReset;

  const OtpVerificationScreen({
    Key? key,
    this.phoneNumber = '',
    this.email,
    this.isSignUp = true,
    this.isPasswordReset = false,
  }) : super(key: key);

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    6,
    (_) => FocusNode(),
  );
  final AuthInterface _authService = SupabaseAuthService();
  bool _isVerifying = false;
  int _resendCountdown = 60;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _startResendTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() {
        if (_resendCountdown > 0) {
          _resendCountdown--;
          _startResendTimer();
        } else {
          _canResend = true;
        }
      });
    });
  }

  Future<void> _resendOTP() async {
    if (!_canResend) return;

    setState(() {
      _isVerifying = true;
      _canResend = false;
    });

    String? result;
    
    if (widget.email != null) {
      // Renvoyer OTP par email
      result = await _authService.sendEmailOTP(
        email: widget.email!,
      );
    } else {
      // Renvoyer OTP par téléphone
      result = await _authService.sendOTP(
        phoneNumber: widget.phoneNumber,
      );
    }

    if (!mounted) return;

    setState(() {
      _isVerifying = false;
      _resendCountdown = 60;
    });

    if (result == null) {
      showSnackBar(context, 'Code de vérification envoyé avec succès');
      _startResendTimer();
    } else {
      showSnackBar(context, result);
      setState(() {
        _canResend = true;
      });
    }
  }

  String _getOtpCode() {
    return _otpControllers.map((controller) => controller.text).join();
  }

  Future<void> _verifyOTP() async {
    final otpCode = _getOtpCode();

    if (otpCode.length != 6) {
      showSnackBar(context, 'Veuillez entrer le code de vérification complet');
      return;
    }

    setState(() {
      _isVerifying = true;
    });

    try {
      String? result;
      
      // Cas de réinitialisation de mot de passe
      if (widget.isPasswordReset) {
        if (widget.email != null) {
          // Vérification OTP par email pour réinitialisation
          result = await _authService.verifyEmailOTP(
            email: widget.email!,
            otp: otpCode,
            isSignUp: false,
          );
        } else {
          // Vérification OTP par téléphone pour réinitialisation
          result = await _authService.verifyPhoneOTP(
            phoneNumber: widget.phoneNumber,
            otp: otpCode,
            isSignUp: false,
          );
        }
        
        if (!mounted) return;
        
        if (result == null) {
          // OTP vérifié, naviguer vers l'écran de réinitialisation de mot de passe
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => ResetPasswordScreen(
                email: widget.email,
                phoneNumber: widget.phoneNumber,
                otpCode: otpCode,
              ),
            ),
          );
          return;
        }
      } 
      // Cas d'inscription
      else if (widget.isSignUp) {
        if (widget.email != null) {
          // Vérification OTP par email pour inscription
          result = await _authService.verifyEmailOTP(
            email: widget.email!,
            otp: otpCode,
            isSignUp: false,
          );
        } else {
          // Vérification OTP par téléphone pour inscription
          result = await _authService.verifyPhoneOTP(
            phoneNumber: widget.phoneNumber,
            otp: otpCode,
            isSignUp: false,
          );
        }
      } 
      // Cas de connexion
      else {
        if (widget.email != null) {
          // Connexion par email avec OTP
          result = await _authService.loginWithEmailOTP(
            email: widget.email!,
            otp: otpCode,
          );
        } else {
          // Connexion par téléphone avec OTP
          result = await _authService.loginWithPhoneOTP(
            phoneNumber: widget.phoneNumber,
            otp: otpCode,
          );
        }
      }

      if (!mounted) return;

      if (result == null) {
        // Succès
        showSnackBar(context, 'Vérification réussie!');
        
        // Vérifier si l'utilisateur a une boutique
        final hasStore = await _authService.hasStore();
        
        if (!mounted) return;
        
        if (hasStore) {
          // Utilisateur a une boutique, aller à l'écran d'accueil
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
          );
        } else {
          // Utilisateur n'a pas de boutique, aller à la configuration
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const StoreSetupScreen(storeCode: '')),
            (route) => false,
          );
        }
      } else {
        // Erreur
        showSnackBar(context, 'Échec de la vérification: $result');
      }
    } catch (e) {
      debugPrint('Exception lors de la vérification OTP: $e');
      if (!mounted) return;
      showSnackBar(context, 'Une erreur s\'est produite lors de la vérification');
    } finally {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AuthTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          widget.email != null 
              ? 'Vérification Email' 
              : 'Vérification Téléphone',
          style: TextStyle(color: AuthTheme.textColor),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: AuthTheme.textColor),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              
              // Animation de vérification
              SizedBox(
                height: 150,
                child: Lottie.asset(
                  widget.email != null
                      ? 'assets/animations/email_verification.json'
                      : 'assets/animations/phone_verification.json',
                  repeat: true,
                ),
              ),
              
              const SizedBox(height: 32),
              
              Text(
                'Code de vérification',
                style: AuthTheme.titleStyle,
              ),
              
              const SizedBox(height: 12),
              
              Text(
                'Nous avons envoyé un code de vérification à',
                style: AuthTheme.subtitleStyle,
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 8),
              
              Text(
                widget.email ?? widget.phoneNumber,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AuthTheme.primaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 40),
              
              // OTP input fields
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  6,
                  (index) => _buildOtpDigitField(index),
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Bouton de vérification
              ElevatedButton(
                onPressed: _isVerifying ? null : _verifyOTP,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AuthTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: _isVerifying
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Vérifier',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
              ),
              
              const SizedBox(height: 24),
              
              // Option de renvoi du code
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Vous n'avez pas reçu le code ? ",
                    style: AuthTheme.subtitleStyle,
                  ),
                  _canResend
                      ? GestureDetector(
                          onTap: _resendOTP,
                          child: Text(
                            'Renvoyer',
                            style: AuthTheme.linkStyle,
                          ),
                        )
                      : Text(
                          'Renvoyer dans $_resendCountdown s',
                          style: TextStyle(
                            color: AuthTheme.primaryColor.withOpacity(0.5),
                          ),
                        ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOtpDigitField(int index) {
    return Container(
      width: 50,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _focusNodes[index].hasFocus
              ? AuthTheme.primaryColor
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: TextField(
        controller: _otpControllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        decoration: const InputDecoration(
          counterText: '',
          border: InputBorder.none,
        ),
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        onChanged: (value) {
          if (value.isNotEmpty && index < 5) {
            FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
          }
          
          // Auto-verify when all digits are entered
          if (index == 5 && value.isNotEmpty) {
            final allFilled = _otpControllers.every((c) => c.text.isNotEmpty);
            if (allFilled) {
              _verifyOTP();
            }
          }
        },
      ),
    );
  }
}
