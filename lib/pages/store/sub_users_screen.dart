import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:traning_app/widgets/snack_bar.dart';

class SubUsersScreen extends StatefulWidget {
  final String storeId;
  final String storeName;
  final Color primaryColor;
  final Color secondaryColor;
  final Color accentColor;

  const SubUsersScreen({
    Key? key,
    required this.storeId,
    required this.storeName,
    required this.primaryColor,
    required this.secondaryColor,
    required this.accentColor,
  }) : super(key: key);

  @override
  State<SubUsersScreen> createState() => _SubUsersScreenState();
}

class _SubUsersScreenState extends State<SubUsersScreen> {
  final supabase = Supabase.instance.client;
  bool _isLoading = false;
  List<Map<String, dynamic>> _subUsers = [];
  
  // Contrôleurs pour l'ajout d'un nouvel utilisateur
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = 'vendeur'; // Par défaut
  
  @override
  void initState() {
    super.initState();
    _loadSubUsers();
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  
  // Charger les sous-utilisateurs de la boutique
  Future<void> _loadSubUsers() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final response = await supabase
          .from('sub_users')
          .select('*')
          .eq('store_id', widget.storeId)
          .order('created_at');
      
      setState(() {
        _subUsers = List<Map<String, dynamic>>.from(response);
      });
    } catch (e) {
      if (mounted) {
        showSnackBar(context, 'Erreur lors du chargement des utilisateurs: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  
  // Ajouter un nouveau sous-utilisateur
  Future<void> _addSubUser() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      // Données du sous-utilisateur
      final subUserData = {
        'store_id': widget.storeId,
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null,
        'phone': _phoneController.text.trim().isNotEmpty ? _phoneController.text.trim() : null,
        'password': _passwordController.text, // Dans une vraie app, il faudrait hasher ce mot de passe
        'role': _selectedRole,
        'is_active': true,
      };
      
      // Insérer les données dans Supabase
      await supabase.from('sub_users').insert(subUserData);
      
      // Réinitialiser le formulaire
      _nameController.clear();
      _emailController.clear();
      _phoneController.clear();
      _passwordController.clear();
      
      // Recharger la liste
      await _loadSubUsers();
      
      if (mounted) {
        showSnackBar(context, 'Utilisateur ajouté avec succès!');
        Navigator.of(context).pop(); // Fermer le dialogue
      }
    } catch (e) {
      if (mounted) {
        showSnackBar(context, 'Erreur lors de l\'ajout de l\'utilisateur: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  
  // Modifier le statut d'un sous-utilisateur (actif/inactif)
  Future<void> _toggleUserStatus(String userId, bool currentStatus) async {
    try {
      await supabase
          .from('sub_users')
          .update({'is_active': !currentStatus})
          .eq('id', userId);
      
      await _loadSubUsers();
      
      if (mounted) {
        showSnackBar(
          context, 
          'Utilisateur ${!currentStatus ? 'activé' : 'désactivé'} avec succès!'
        );
      }
    } catch (e) {
      if (mounted) {
        showSnackBar(context, 'Erreur lors de la modification du statut: ${e.toString()}');
      }
    }
  }
  
  // Supprimer un sous-utilisateur
  Future<void> _deleteSubUser(String userId) async {
    try {
      await supabase
          .from('sub_users')
          .delete()
          .eq('id', userId);
      
      await _loadSubUsers();
      
      if (mounted) {
        showSnackBar(context, 'Utilisateur supprimé avec succès!');
      }
    } catch (e) {
      if (mounted) {
        showSnackBar(context, 'Erreur lors de la suppression: ${e.toString()}');
      }
    }
  }
  
  // Afficher le dialogue pour ajouter un nouvel utilisateur
  void _showAddUserDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un utilisateur'),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nom complet',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Veuillez entrer un nom';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email (optionnel)',
                    prefixIcon: Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Téléphone (optionnel)',
                    prefixIcon: Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Mot de passe',
                    prefixIcon: Icon(Icons.lock),
                  ),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return 'Le mot de passe doit contenir au moins 6 caractères';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedRole,
                  decoration: const InputDecoration(
                    labelText: 'Rôle',
                    prefixIcon: Icon(Icons.badge),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'admin',
                      child: Text('Administrateur'),
                    ),
                    DropdownMenuItem(
                      value: 'manager',
                      child: Text('Gestionnaire'),
                    ),
                    DropdownMenuItem(
                      value: 'vendeur',
                      child: Text('Vendeur'),
                    ),
                    DropdownMenuItem(
                      value: 'caissier',
                      child: Text('Caissier'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedRole = value!;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: _isLoading ? null : _addSubUser,
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.primaryColor,
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Ajouter'),
          ),
        ],
      ),
    );
  }
  
  // Obtenir l'icône correspondant au rôle
  IconData _getRoleIcon(String role) {
    switch (role) {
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
    switch (role) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Utilisateurs de ${widget.storeName}'),
        backgroundColor: widget.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading && _subUsers.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : _subUsers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Aucun utilisateur',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ajoutez des utilisateurs pour votre boutique',
                        style: TextStyle(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _showAddUserDialog,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        icon: const Icon(Icons.person_add),
                        label: const Text('Ajouter un utilisateur'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadSubUsers,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _subUsers.length,
                    itemBuilder: (context, index) {
                      final user = _subUsers[index];
                      final isActive = user['is_active'] ?? false;
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: isActive 
                                ? widget.secondaryColor.withOpacity(0.3)
                                : Colors.grey.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: isActive
                                        ? widget.secondaryColor.withOpacity(0.2)
                                        : Colors.grey[200],
                                    child: Icon(
                                      _getRoleIcon(user['role'] ?? 'vendeur'),
                                      color: isActive
                                          ? widget.secondaryColor
                                          : Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          user['name'] ?? 'Sans nom',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          _getRoleText(user['role'] ?? 'vendeur'),
                                          style: TextStyle(
                                            color: isActive
                                                ? widget.secondaryColor
                                                : Colors.grey,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Switch(
                                    value: isActive,
                                    activeColor: widget.accentColor,
                                    onChanged: (value) => _toggleUserStatus(
                                      user['id'],
                                      isActive,
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 24),
                              if (user['email'] != null && user['email'].toString().isNotEmpty)
                                ListTile(
                                  leading: const Icon(Icons.email),
                                  title: Text(user['email']),
                                  contentPadding: EdgeInsets.zero,
                                  dense: true,
                                ),
                              if (user['phone'] != null && user['phone'].toString().isNotEmpty)
                                ListTile(
                                  leading: const Icon(Icons.phone),
                                  title: Text(user['phone']),
                                  contentPadding: EdgeInsets.zero,
                                  dense: true,
                                ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    onPressed: () => _deleteSubUser(user['id']),
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    label: const Text(
                                      'Supprimer',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: _subUsers.isNotEmpty
          ? FloatingActionButton(
              onPressed: _showAddUserDialog,
              backgroundColor: widget.primaryColor,
              child: const Icon(Icons.person_add),
            )
          : null,
    );
  }
}
