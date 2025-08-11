import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:traning_app/Service/phone_auth_service.dart';
import 'package:traning_app/pages/auth/login_screen.dart';
import 'package:traning_app/pages/auth/otp_verification_screen.dart';
import 'package:traning_app/widgets/snack_bar.dart';

class PhoneLoginScreen extends StatefulWidget {
  final bool isSignUp;

  const PhoneLoginScreen({Key? key, this.isSignUp = true}) : super(key: key);

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final PhoneAuthService _phoneAuthService = PhoneAuthService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  String _completePhoneNumber = '';
  bool _isValidNumber = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendOTP() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_isValidNumber || _completePhoneNumber.isEmpty) {
      showSnackBar(context, 'Veuillez entrer un numéro de téléphone valide');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      debugPrint('Envoi de l\'OTP au numéro: $_completePhoneNumber');

      final result = await _phoneAuthService.sendOTP(
        phoneNumber: _completePhoneNumber,
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      if (result == null) {
        debugPrint(
          'OTP envoyé avec succès, navigation vers l\'écran de vérification',
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OtpVerificationScreen(
              phoneNumber: _completePhoneNumber,
              isSignUp: widget.isSignUp,
            ),
          ),
        );
      } else {
        debugPrint('Échec de l\'envoi d\'OTP: $result');
        showSnackBar(context, result);
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      debugPrint('Erreur lors de l\'envoi d\'OTP: $e');
      showSnackBar(context, 'Une erreur s\'est produite. Veuillez réessayer.');
    }
  }

  void _onPhoneNumberChanged(PhoneNumber phone) {
    setState(() {
      _completePhoneNumber = phone.completeNumber;
      _isValidNumber = phone.completeNumber.isNotEmpty;
    });

    debugPrint('Numéro complet: ${phone.completeNumber}');
    debugPrint('Code pays: ${phone.countryCode}');
    debugPrint('Numéro: ${phone.number}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isSignUp
              ? 'Inscription par téléphone'
              : 'Connexion par téléphone',
        ),
        elevation: 0,
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),

                // Phone illustration
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.phone_android,
                    size: 60,
                    color: theme.primaryColor,
                  ),
                ),

                const SizedBox(height: 32),

                Text(
                  widget.isSignUp ? 'Créer un compte' : 'Connexion',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  'Nous allons envoyer un code de vérification à votre téléphone',
                  style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 40),

                // Phone number input with country code using IntlPhoneField
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: IntlPhoneField(
                    controller: _phoneController,
                    decoration: InputDecoration(
                      labelText: 'Numéro de téléphone',
                      hintText: 'Entrez votre numéro',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: theme.primaryColor),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.red),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.red),
                      ),
                    ),
                    initialCountryCode: 'CI', // Côte d'Ivoire
                    onChanged: _onPhoneNumberChanged,
                    invalidNumberMessage: 'Numéro de téléphone invalide',
                    searchText: 'Rechercher un pays',
                    dropdownIcon: const Icon(Icons.arrow_drop_down),
                    flagsButtonPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                    ),
                    showDropdownIcon: true,
                    disableLengthCheck: false,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (phone) {
                      if (phone == null || phone.number.isEmpty) {
                        return 'Veuillez entrer votre numéro de téléphone';
                      }
                      if (!_isValidNumber) {
                        return 'Numéro de téléphone invalide';
                      }
                      return null;
                    },

                    // Limiter les pays affichés pour une meilleure UX
                  ),
                ),

                const SizedBox(height: 40),

                // Continue button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _sendOTP,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: theme.primaryColor.withOpacity(
                        0.6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: _isLoading ? 0 : 2,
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
                            'Continuer',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 24),

                // Switch to email authentication
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Préférez-vous utiliser l\'email? ',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    GestureDetector(
                      onTap: _isLoading
                          ? null
                          : () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LoginScreen(),
                                ),
                              );
                            },
                      child: Text(
                        'Connexion par Email',
                        style: TextStyle(
                          color: _isLoading ? Colors.grey : theme.primaryColor,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Debug info (à supprimer en production)
                if (_completePhoneNumber.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(top: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Debug Info:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          'Numéro formaté: $_completePhoneNumber',
                          style: const TextStyle(fontSize: 11),
                        ),
                        Text(
                          'Valide: $_isValidNumber',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
