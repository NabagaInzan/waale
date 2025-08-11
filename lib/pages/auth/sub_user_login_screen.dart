import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:traning_app/pages/Home/hme_sreen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SubUserLoginScreen extends StatefulWidget {
  final String storeCode;
  
  const SubUserLoginScreen({
    Key? key,
    required this.storeCode,
  }) : super(key: key);

  @override
  State<SubUserLoginScreen> createState() => _SubUserLoginScreenState();
}

class _SubUserLoginScreenState extends State<SubUserLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  
  final supabase = Supabase.instance.client;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Informations sur la boutique
  Map<String, dynamic>? _storeInfo;
  bool _isLoadingStore = true;
  
  @override
  void initState() {
    super.initState();
    _loadStoreInfo();
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  
  // Charger les informations de la boutique
  Future<void> _loadStoreInfo() async {
    try {
      final response = await supabase
          .from('stores')
          .select('id, name, primary_color, secondary_color, accent_color, logo_url')
          .eq('store_code', widget.storeCode)
          .single();
      
      setState(() {
        _storeInfo = response;
        _isLoadingStore = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Boutique introuvable';
          _isLoadingStore = false;
        });
      }
    }
  }
  
  // Connexion du mini-utilisateur
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      // Vérifier si la boutique existe
      if (_storeInfo == null) {
        throw Exception('Boutique introuvable');
      }
      
      // Vérifier les identifiants du mini-utilisateur
      final response = await supabase
          .from('sub_users')
          .select('id, name, role, is_active')
          .eq('store_id', _storeInfo!['id'])
          .eq('name', _nameController.text.trim())
          .eq('password', _passwordController.text)
          .eq('is_active', true)
          .maybeSingle();
      
      if (response == null) {
        throw Exception('Nom d\'utilisateur ou mot de passe incorrect');
      }
      
      // Stocker les informations de session dans les préférences partagées
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('sub_user_id', response['id']);
      await prefs.setString('sub_user_name', response['name']);
      await prefs.setString('sub_user_role', response['role']);
      await prefs.setString('store_id', _storeInfo!['id']);
      await prefs.setString('store_name', _storeInfo!['name']);
      
      if (!mounted) return;
      
      // Naviguer vers l'écran d'accueil
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      
      setState(() {
        _errorMessage = e.toString().contains('Exception:') 
            ? e.toString().split('Exception: ')[1]
            : 'Erreur de connexion';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  
  // Couleur primaire de la boutique
  Color get _primaryColor {
    if (_storeInfo != null && _storeInfo!['primary_color'] != null) {
      try {
        return Color(int.parse(_storeInfo!['primary_color']));
      } catch (e) {
        return Colors.blue;
      }
    }
    return Colors.blue;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoadingStore
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage == 'Boutique introuvable'
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 80,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Boutique introuvable',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Le code de boutique "${widget.storeCode}" n\'existe pas',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Retour'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 60),
                        // Logo ou nom de la boutique
                        Center(
                          child: _storeInfo != null && _storeInfo!['logo_url'] != null
                              ? CircleAvatar(
                                  radius: 50,
                                  backgroundImage: NetworkImage(_storeInfo!['logo_url']),
                                )
                              : CircleAvatar(
                                  radius: 50,
                                  backgroundColor: _primaryColor.withOpacity(0.2),
                                  child: Icon(
                                    Icons.store,
                                    size: 50,
                                    color: _primaryColor,
                                  ),
                                ),
                        ),
                        const SizedBox(height: 24),
                        // Nom de la boutique
                        Text(
                          _storeInfo != null ? _storeInfo!['name'] : 'Connexion',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Connectez-vous avec vos identifiants',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 40),
                        // Formulaire de connexion
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              // Champ nom d'utilisateur
                              TextFormField(
                                controller: _nameController,
                                decoration: const InputDecoration(
                                  labelText: 'Nom d\'utilisateur',
                                  prefixIcon: Icon(Icons.person),
                                  border: OutlineInputBorder(),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Veuillez entrer votre nom d\'utilisateur';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              // Champ mot de passe
                              TextFormField(
                                controller: _passwordController,
                                decoration: const InputDecoration(
                                  labelText: 'Mot de passe',
                                  prefixIcon: Icon(Icons.lock),
                                  border: OutlineInputBorder(),
                                ),
                                obscureText: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Veuillez entrer votre mot de passe';
                                  }
                                  return null;
                                },
                              ),
                              if (_errorMessage != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: Text(
                                    _errorMessage!,
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 24),
                              // Bouton de connexion
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _login,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _primaryColor,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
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
                                          'Se connecter',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Lien pour revenir à la connexion normale
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Retour à la connexion principale'),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
