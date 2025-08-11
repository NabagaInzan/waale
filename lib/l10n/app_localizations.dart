import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'appTitle': 'Store Manager',
      'login': 'Login',
      'signup': 'Sign Up',
      'email': 'Email',
      'password': 'Password',
      'phoneNumber': 'Phone Number',
      'continueText': 'Continue',
      'verify': 'Verify',
      'verificationCode': 'Verification Code',
      'didntReceiveCode': 'Didn\'t receive the code?',
      'resend': 'Resend',
      'resendIn': 'Resend in',
      'createAccount': 'Create Account',
      'loginWithPhone': 'Login with Phone',
      'loginWithEmail': 'Login with Email',
      'signupWithPhone': 'Sign Up with Phone',
      'signupWithEmail': 'Sign Up with Email',
      'preferEmail': 'Prefer to use email?',
      'preferPhone': 'Prefer to use phone?',
      'storeName': 'Store Name',
      'storeDescription': 'Store Description',
      'storeSetup': 'Store Setup',
      'createStore': 'Create Your Store',
      'chooseThemeColors': 'Choose Theme Colors',
      'primaryColor': 'Primary Color',
      'secondaryColor': 'Secondary Color',
      'accentColor': 'Accent Color',
      'uploadLogo': 'Upload Logo',
      'save': 'Save',
      'dashboard': 'Dashboard',
      'products': 'Products',
      'sales': 'Sales',
      'orders': 'Orders',
      'customers': 'Customers',
      'inventory': 'Inventory',
      'settings': 'Settings',
      'logout': 'Logout',
      'welcome': 'Welcome',
      'recentActivity': 'Recent Activity',
      'noActivity': 'No recent activity',
      'errorOccurred': 'An error occurred',
      'pleaseWait': 'Please wait...',
      'success': 'Success',
      'error': 'Error',
      'invalidEmail': 'Invalid email address',
      'invalidPassword': 'Password must be at least 6 characters',
      'invalidPhone': 'Invalid phone number',
      'enterCompleteCode': 'Please enter the complete verification code',
      'verificationFailed': 'Verification failed',
      'phoneVerified': 'Phone verified successfully!',
      'storeCreated': 'Store created successfully!',
      'noStoreFound': 'No store found. Please create one.',
      'addProduct': 'Add Product',
    },
    'fr': {
      'appTitle': 'Gestionnaire de Boutique',
      'login': 'Connexion',
      'signup': 'Inscription',
      'email': 'Email',
      'password': 'Mot de passe',
      'phoneNumber': 'Numéro de téléphone',
      'continueText': 'Continuer',
      'verify': 'Vérifier',
      'verificationCode': 'Code de vérification',
      'didntReceiveCode': 'Vous n\'avez pas reçu le code?',
      'resend': 'Renvoyer',
      'resendIn': 'Renvoyer dans',
      'createAccount': 'Créer un compte',
      'loginWithPhone': 'Connexion par téléphone',
      'loginWithEmail': 'Connexion par email',
      'signupWithPhone': 'Inscription par téléphone',
      'signupWithEmail': 'Inscription par email',
      'preferEmail': 'Préférez-vous utiliser l\'email?',
      'preferPhone': 'Préférez-vous utiliser le téléphone?',
      'storeName': 'Nom de la boutique',
      'storeDescription': 'Description de la boutique',
      'storeSetup': 'Configuration de la boutique',
      'createStore': 'Créez votre boutique',
      'chooseThemeColors': 'Choisissez les couleurs du thème',
      'primaryColor': 'Couleur principale',
      'secondaryColor': 'Couleur secondaire',
      'accentColor': 'Couleur d\'accent',
      'uploadLogo': 'Télécharger un logo',
      'save': 'Enregistrer',
      'dashboard': 'Tableau de bord',
      'products': 'Produits',
      'sales': 'Ventes',
      'orders': 'Commandes',
      'customers': 'Clients',
      'inventory': 'Inventaire',
      'settings': 'Paramètres',
      'logout': 'Déconnexion',
      'welcome': 'Bienvenue',
      'recentActivity': 'Activité récente',
      'noActivity': 'Aucune activité récente',
      'errorOccurred': 'Une erreur s\'est produite',
      'pleaseWait': 'Veuillez patienter...',
      'success': 'Succès',
      'error': 'Erreur',
      'invalidEmail': 'Adresse email invalide',
      'invalidPassword': 'Le mot de passe doit contenir au moins 6 caractères',
      'invalidPhone': 'Numéro de téléphone invalide',
      'enterCompleteCode': 'Veuillez entrer le code de vérification complet',
      'verificationFailed': 'Échec de la vérification',
      'phoneVerified': 'Numéro de téléphone vérifié avec succès!',
      'storeCreated': 'Boutique créée avec succès!',
      'noStoreFound': 'Aucune boutique trouvée. Veuillez en créer une.',
      'addProduct': 'Ajouter un produit',
    },
  };

  String get appTitle => _localizedValues[locale.languageCode]?['appTitle'] ?? 'Store Manager';
  
  String get login => _localizedValues[locale.languageCode]?['login'] ?? 'Login';
  
  String get signup => _localizedValues[locale.languageCode]?['signup'] ?? 'Sign Up';
  
  String get email => _localizedValues[locale.languageCode]?['email'] ?? 'Email';
  
  String get password => _localizedValues[locale.languageCode]?['password'] ?? 'Password';
  
  String get phoneNumber => _localizedValues[locale.languageCode]?['phoneNumber'] ?? 'Phone Number';
  
  String get continueText => _localizedValues[locale.languageCode]?['continueText'] ?? 'Continue';
  
  String get verify => _localizedValues[locale.languageCode]?['verify'] ?? 'Verify';
  
  String get verificationCode => _localizedValues[locale.languageCode]?['verificationCode'] ?? 'Verification Code';
  
  String get didntReceiveCode => _localizedValues[locale.languageCode]?['didntReceiveCode'] ?? 'Didn\'t receive the code?';
  
  String get resend => _localizedValues[locale.languageCode]?['resend'] ?? 'Resend';
  
  String get resendIn => _localizedValues[locale.languageCode]?['resendIn'] ?? 'Resend in';
  
  String get createAccount => _localizedValues[locale.languageCode]?['createAccount'] ?? 'Create Account';
  
  String get loginWithPhone => _localizedValues[locale.languageCode]?['loginWithPhone'] ?? 'Login with Phone';
  
  String get loginWithEmail => _localizedValues[locale.languageCode]?['loginWithEmail'] ?? 'Login with Email';
  
  String get signupWithPhone => _localizedValues[locale.languageCode]?['signupWithPhone'] ?? 'Sign Up with Phone';
  
  String get signupWithEmail => _localizedValues[locale.languageCode]?['signupWithEmail'] ?? 'Sign Up with Email';
  
  String get preferEmail => _localizedValues[locale.languageCode]?['preferEmail'] ?? 'Prefer to use email?';
  
  String get preferPhone => _localizedValues[locale.languageCode]?['preferPhone'] ?? 'Prefer to use phone?';
  
  String get storeName => _localizedValues[locale.languageCode]?['storeName'] ?? 'Store Name';
  
  String get storeDescription => _localizedValues[locale.languageCode]?['storeDescription'] ?? 'Store Description';
  
  String get storeSetup => _localizedValues[locale.languageCode]?['storeSetup'] ?? 'Store Setup';
  
  String get createStore => _localizedValues[locale.languageCode]?['createStore'] ?? 'Create Your Store';
  
  String get chooseThemeColors => _localizedValues[locale.languageCode]?['chooseThemeColors'] ?? 'Choose Theme Colors';
  
  String get primaryColor => _localizedValues[locale.languageCode]?['primaryColor'] ?? 'Primary Color';
  
  String get secondaryColor => _localizedValues[locale.languageCode]?['secondaryColor'] ?? 'Secondary Color';
  
  String get accentColor => _localizedValues[locale.languageCode]?['accentColor'] ?? 'Accent Color';
  
  String get uploadLogo => _localizedValues[locale.languageCode]?['uploadLogo'] ?? 'Upload Logo';
  
  String get save => _localizedValues[locale.languageCode]?['save'] ?? 'Save';
  
  String get dashboard => _localizedValues[locale.languageCode]?['dashboard'] ?? 'Dashboard';
  
  String get products => _localizedValues[locale.languageCode]?['products'] ?? 'Products';
  
  String get sales => _localizedValues[locale.languageCode]?['sales'] ?? 'Sales';
  
  String get orders => _localizedValues[locale.languageCode]?['orders'] ?? 'Orders';
  
  String get customers => _localizedValues[locale.languageCode]?['customers'] ?? 'Customers';
  
  String get inventory => _localizedValues[locale.languageCode]?['inventory'] ?? 'Inventory';
  
  String get settings => _localizedValues[locale.languageCode]?['settings'] ?? 'Settings';
  
  String get logout => _localizedValues[locale.languageCode]?['logout'] ?? 'Logout';
  
  String get welcome => _localizedValues[locale.languageCode]?['welcome'] ?? 'Welcome';
  
  String get recentActivity => _localizedValues[locale.languageCode]?['recentActivity'] ?? 'Recent Activity';
  
  String get noActivity => _localizedValues[locale.languageCode]?['noActivity'] ?? 'No recent activity';
  
  String get errorOccurred => _localizedValues[locale.languageCode]?['errorOccurred'] ?? 'An error occurred';
  
  String get pleaseWait => _localizedValues[locale.languageCode]?['pleaseWait'] ?? 'Please wait...';
  
  String get success => _localizedValues[locale.languageCode]?['success'] ?? 'Success';
  
  String get error => _localizedValues[locale.languageCode]?['error'] ?? 'Error';
  
  String get invalidEmail => _localizedValues[locale.languageCode]?['invalidEmail'] ?? 'Invalid email address';
  
  String get invalidPassword => _localizedValues[locale.languageCode]?['invalidPassword'] ?? 'Password must be at least 6 characters';
  
  String get invalidPhone => _localizedValues[locale.languageCode]?['invalidPhone'] ?? 'Invalid phone number';
  
  String get enterCompleteCode => _localizedValues[locale.languageCode]?['enterCompleteCode'] ?? 'Please enter the complete verification code';
  
  String get verificationFailed => _localizedValues[locale.languageCode]?['verificationFailed'] ?? 'Verification failed';
  
  String get phoneVerified => _localizedValues[locale.languageCode]?['phoneVerified'] ?? 'Phone verified successfully!';
  
  String get storeCreated => _localizedValues[locale.languageCode]?['storeCreated'] ?? 'Store created successfully!';
  
  String get noStoreFound => _localizedValues[locale.languageCode]?['noStoreFound'] ?? 'No store found. Please create one.';
  
  String get addProduct => _localizedValues[locale.languageCode]?['addProduct'] ?? 'Add Product';
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'fr'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
