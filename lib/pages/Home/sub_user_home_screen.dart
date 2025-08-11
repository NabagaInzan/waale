import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:traning_app/pages/auth/phone_login_screen.dart';
import 'package:traning_app/widgets/snack_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SubUserHomeScreen extends StatefulWidget {
  const SubUserHomeScreen({Key? key}) : super(key: key);

  @override
  State<SubUserHomeScreen> createState() => _SubUserHomeScreenState();
}

class _SubUserHomeScreenState extends State<SubUserHomeScreen> {
  final supabase = Supabase.instance.client;
  bool _isLoading = true;
  
  // Informations du mini-utilisateur
  String _userName = '';
  String _userRole = '';
  String _storeName = '';
  
  // Informations de la boutique
  Map<String, dynamic>? _storeInfo;
  
  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }
  
  // Charger les informations de l'utilisateur et de la boutique
  Future<void> _loadUserInfo() async {
    try {
      // Récupérer les informations de session
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString('sub_user_id');
      final userName = prefs.getString('sub_user_name');
      final userRole = prefs.getString('sub_user_role');
      final storeId = prefs.getString('store_id');
      final storeName = prefs.getString('store_name');
      
      if (userId == null || storeId == null) {
        // Si les informations de session ne sont pas disponibles, déconnecter l'utilisateur
        _logout();
        return;
      }
      
      // Récupérer les informations de la boutique
      final storeResponse = await supabase
          .from('stores')
          .select('id, name, primary_color, secondary_color, accent_color, logo_url')
          .eq('id', storeId)
          .single();
      
      // Vérifier que l'utilisateur existe toujours et est actif
      final userResponse = await supabase
          .from('sub_users')
          .select('id, name, role, is_active')
          .eq('id', userId)
          .eq('is_active', true)
          .maybeSingle();
      
      if (userResponse == null) {
        // Si l'utilisateur n'existe plus ou n'est plus actif, déconnecter
        _logout();
        return;
      }
      
      if (mounted) {
        setState(() {
          _userName = userName ?? userResponse['name'];
          _userRole = userRole ?? userResponse['role'];
          _storeName = storeName ?? storeResponse['name'];
          _storeInfo = storeResponse;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        showSnackBar(context, 'Erreur lors du chargement des informations: ${e.toString()}');
        _logout();
      }
    }
  }
  
  // Déconnexion
  Future<void> _logout() async {
    try {
      // Supprimer les informations de session
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('sub_user_id');
      await prefs.remove('sub_user_name');
      await prefs.remove('sub_user_role');
      await prefs.remove('store_id');
      await prefs.remove('store_name');
      
      if (!mounted) return;
      
      // Naviguer vers l'écran de connexion
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PhoneLoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        showSnackBar(context, 'Erreur lors de la déconnexion: ${e.toString()}');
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
  
  // Couleur secondaire de la boutique
  Color get _secondaryColor {
    if (_storeInfo != null && _storeInfo!['secondary_color'] != null) {
      try {
        return Color(int.parse(_storeInfo!['secondary_color']));
      } catch (e) {
        return Colors.lightBlue;
      }
    }
    return Colors.lightBlue;
  }
  
  // Couleur d'accent de la boutique (utilisée dans l'interface)
  Color get _accentColor {
    if (_storeInfo != null && _storeInfo!['accent_color'] != null) {
      try {
        return Color(int.parse(_storeInfo!['accent_color']));
      } catch (e) {
        return Colors.orange;
      }
    }
    return Colors.orange;
  }
  
  // Obtenir l'icône correspondant au rôle
  IconData _getRoleIcon(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return Icons.admin_panel_settings;
      case 'manager':
        return Icons.manage_accounts;
      case 'vendeur':
        return Icons.sell;
      case 'caissier':
        return Icons.point_of_sale;
      default:
        return Icons.person;
    }
  }
  
  // Obtenir le texte correspondant au rôle
  String _getRoleText(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return 'Administrateur';
      case 'manager':
        return 'Gestionnaire';
      case 'vendeur':
        return 'Vendeur';
      case 'caissier':
        return 'Caissier';
      default:
        return 'Utilisateur';
    }
  }
  
  // Construire les fonctionnalités disponibles selon le rôle
  List<Widget> _buildFeatures() {
    final features = <Widget>[];
    
    // Fonctionnalités communes à tous les rôles
    features.add(
      _buildFeatureCard(
        icon: Icons.dashboard,
        title: 'Tableau de bord',
        description: 'Aperçu des activités de la boutique',
        onTap: () {
          showSnackBar(context, 'Tableau de bord - Fonctionnalité à venir');
        },
      ),
    );
    
    // Fonctionnalités spécifiques aux vendeurs et rôles supérieurs
    if (['admin', 'manager', 'vendeur'].contains(_userRole.toLowerCase())) {
      features.add(
        _buildFeatureCard(
          icon: Icons.shopping_cart,
          title: 'Ventes',
          description: 'Gérer les ventes et les commandes',
          onTap: () {
            showSnackBar(context, 'Ventes - Fonctionnalité à venir');
          },
        ),
      );
      
      features.add(
        _buildFeatureCard(
          icon: Icons.inventory,
          title: 'Produits',
          description: 'Consulter le catalogue de produits',
          onTap: () {
            showSnackBar(context, 'Produits - Fonctionnalité à venir');
          },
        ),
      );
    }
    
    // Fonctionnalités spécifiques aux caissiers et rôles supérieurs
    if (['admin', 'manager', 'caissier'].contains(_userRole.toLowerCase())) {
      features.add(
        _buildFeatureCard(
          icon: Icons.point_of_sale,
          title: 'Caisse',
          description: 'Gérer les transactions et encaissements',
          onTap: () {
            showSnackBar(context, 'Caisse - Fonctionnalité à venir');
          },
        ),
      );
    }
    
    // Fonctionnalités spécifiques aux managers et admins
    if (['admin', 'manager'].contains(_userRole.toLowerCase())) {
      features.add(
        _buildFeatureCard(
          icon: Icons.bar_chart,
          title: 'Rapports',
          description: 'Statistiques et analyses des ventes',
          onTap: () {
            showSnackBar(context, 'Rapports - Fonctionnalité à venir');
          },
        ),
      );
      
      features.add(
        _buildFeatureCard(
          icon: Icons.people,
          title: 'Clients',
          description: 'Gestion de la clientèle',
          onTap: () {
            showSnackBar(context, 'Clients - Fonctionnalité à venir');
          },
        ),
      );
    }
    
    // Fonctionnalités spécifiques aux admins
    if (['admin'].contains(_userRole.toLowerCase())) {
      features.add(
        _buildFeatureCard(
          icon: Icons.settings,
          title: 'Paramètres',
          description: 'Configuration de la boutique',
          onTap: () {
            showSnackBar(context, 'Paramètres - Fonctionnalité à venir');
          },
        ),
      );
      
      features.add(
        _buildFeatureCard(
          icon: Icons.person_add,
          title: 'Utilisateurs',
          description: 'Gestion des utilisateurs',
          onTap: () {
            showSnackBar(context, 'Utilisateurs - Fonctionnalité à venir');
          },
        ),
      );
    }
    
    return features;
  }
  
  // Carte pour une fonctionnalité
  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 40,
                color: _primaryColor,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_storeName),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Déconnexion',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // En-tête avec informations utilisateur
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _primaryColor.withOpacity(0.1),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: _secondaryColor.withOpacity(0.2),
                          child: Icon(
                            _getRoleIcon(_userRole),
                            color: _secondaryColor,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _userName,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _secondaryColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _getRoleText(_userRole),
                                  style: TextStyle(
                                    color: _secondaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Titre des fonctionnalités
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Fonctionnalités disponibles',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _primaryColor,
                      ),
                    ),
                  ),
                  
                  // Grille des fonctionnalités
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.9,
                      children: _buildFeatures(),
                    ),
                  ),
                  
                  // Bannière utilisant la couleur d'accent
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _accentColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _accentColor, width: 1),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: _accentColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Bienvenue dans votre espace ${_getRoleText(_userRole).toLowerCase()}. Vous avez accès aux fonctionnalités correspondant à votre rôle.',
                            style: TextStyle(color: _accentColor.withOpacity(0.8)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}
