import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:traning_app/pages/Home/hme_sreen.dart';
import 'package:traning_app/pages/store/sub_users_screen.dart';
import 'package:traning_app/widgets/snack_bar.dart';
import 'package:flutter/services.dart';

class StoreSetupScreen extends StatefulWidget {
  final String storeCode;
  const StoreSetupScreen({Key? key, required this.storeCode}) : super(key: key);

  @override
  State<StoreSetupScreen> createState() => _StoreSetupScreenState();
}

class _StoreSetupScreenState extends State<StoreSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _storeNameController = TextEditingController();
  final _storeDescriptionController = TextEditingController();
  final _storeCodeController = TextEditingController();
  
  final supabase = Supabase.instance.client;
  bool _isLoading = false;
  String _storeId = ''; // ID de la boutique après création
  
  // Couleurs du thème de la boutique - palettes professionnelles
  final List<Map<String, Color>> _colorThemes = [
    {
      'primary': const Color(0xFF1A237E), // Bleu profond
      'secondary': const Color(0xFF303F9F),
      'accent': const Color(0xFFFF4081),
    },
    {
      'primary': const Color(0xFF006064), // Sarcelle
      'secondary': const Color(0xFF00838F),
      'accent': const Color(0xFFFFD54F),
    },
    {
      'primary': const Color(0xFF880E4F), // Bordeaux
      'secondary': const Color(0xFFC2185B),
      'accent': const Color(0xFF64FFDA),
    },
    {
      'primary': const Color(0xFF3E2723), // Marron
      'secondary': const Color(0xFF5D4037),
      'accent': const Color(0xFF76FF03),
    },
    {
      'primary': const Color(0xFF263238), // Bleu-gris
      'secondary': const Color(0xFF455A64),
      'accent': const Color(0xFFFFAB40),
    },
    {
      'primary': const Color(0xFF01579B), // Bleu clair
      'secondary': const Color(0xFF0288D1),
      'accent': const Color(0xFFFF6E40),
    },
  ];
  
  // Couleurs personnalisées
  Color _customPrimaryColor = Colors.blue;
  Color _customSecondaryColor = Colors.lightBlue;
  Color _customAccentColor = Colors.orange;
  
  int _selectedThemeIndex = 0;
  Color get _primaryColor => _selectedThemeIndex == -1 
      ? _customPrimaryColor 
      : _colorThemes[_selectedThemeIndex]['primary']!;
  Color get _secondaryColor => _selectedThemeIndex == -1 
      ? _customSecondaryColor 
      : _colorThemes[_selectedThemeIndex]['secondary']!;
  Color get _accentColor => _selectedThemeIndex == -1 
      ? _customAccentColor 
      : _colorThemes[_selectedThemeIndex]['accent']!;
  
  // Image selection
  bool _hasSelectedImage = false;
  String? _imageUrl;
  
  @override
  void dispose() {
    _storeNameController.dispose();
    _storeDescriptionController.dispose();
    _storeCodeController.dispose();
    super.dispose();
  }

  // Générer les initiales à partir du nom de la boutique
  String _getInitials(String name) {
    if (name.isEmpty) return '';
    
    final words = name.trim().split(' ');
    if (words.length == 1) {
      return words[0].substring(0, min(2, words[0].length)).toUpperCase();
    }
    
    return (words[0][0] + words[words.length > 1 ? 1 : 0][0]).toUpperCase();
  }
  
  // Générer un code de boutique à partir du nom
  String _generateStoreCode(String name) {
    if (name.isEmpty) return '';
    
    // Enlever les accents et caractères spéciaux
    final normalized = name.trim()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(' ', '_')
        .toLowerCase();
    
    // Ajouter un nombre aléatoire pour éviter les doublons
    final random = Random().nextInt(1000).toString().padLeft(3, '0');
    
    return '${normalized}_$random';
  }

  // Enregistrer les données de la boutique dans Supabase
  Future<void> _saveStore() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        showSnackBar(context, 'Vous devez être connecté pour créer une boutique');
        return;
      }
      
      // Vérifier si le code de boutique est unique
      final storeCode = _storeCodeController.text.trim();
      final existingStores = await supabase
          .from('stores')
          .select('id')
          .eq('store_code', storeCode);
      
      if (existingStores.isNotEmpty) {
        if (!mounted) return;
        showSnackBar(context, 'Ce code de boutique existe déjà. Veuillez en choisir un autre.');
        setState(() {
          _isLoading = false;
        });
        return;
      }
      
      // Vérifier si l'utilisateur existe dans la table users
      final userExists = await supabase
          .from('users')
          .select('id')
          .eq('id', user.id);
      
      // Si l'utilisateur n'existe pas, l'ajouter d'abord
      if (userExists.isEmpty) {
        await supabase.from('users').insert({
          'id': user.id,
          'email': user.email,
          'phone': user.phone,
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        });
      }
      
      // Données de la boutique
      final storeData = {
        'name': _storeNameController.text.trim(),
        'description': _storeDescriptionController.text.trim(),
        'store_code': storeCode,
        'primary_color': _primaryColor.value.toString(),
        'secondary_color': _secondaryColor.value.toString(),
        'accent_color': _accentColor.value.toString(),
        'logo_url': _imageUrl,
        'user_id': user.id,
        'created_at': DateTime.now().toIso8601String(),
      };
      
      // Insérer les données de la boutique dans Supabase
      final response = await supabase.from('stores').insert(storeData).select();
      debugPrint('Réponse de création de boutique: $response');
      
      // Stocker l'ID de la boutique pour permettre la gestion des mini-utilisateurs
      if (response.isNotEmpty) {
        setState(() {
          _storeId = response[0]['id'].toString();
        });
        debugPrint('ID de la boutique créée: $_storeId');
        
        // Vérifier si la table sub_users existe, sinon la créer
        try {
          // Cette requête vérifie simplement si la table existe
          await supabase.from('sub_users').select('id').limit(1);
        } catch (e) {
          // Si la table n'existe pas, on peut afficher un message mais on ne peut pas la créer
          // depuis le client Flutter (cela nécessite des droits d'admin sur Supabase)
          debugPrint('La table sub_users n\'existe pas encore: ${e.toString()}');
        }
      }
      
      if (!mounted) return;
      
      showSnackBar(context, 'Boutique créée avec succès!');
      
      // Afficher une boîte de dialogue pour demander si l'utilisateur veut ajouter des mini-utilisateurs
      if (_storeId.isNotEmpty) {
        _showAddUsersPrompt();
      } else {
        // Naviguer vers l'écran d'accueil si pas d'ID de boutique
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (!mounted) return;
      debugPrint('Erreur détaillée: ${e.toString()}');
      showSnackBar(context, 'Erreur lors de la création de la boutique: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurer votre boutique'),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Store logo/image
                Center(
                  child: GestureDetector(
                    onTap: () {
                      // In a real app, this would open an image picker
                      setState(() {
                        _hasSelectedImage = !_hasSelectedImage;
                      });
                    },
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: _primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _primaryColor.withOpacity(0.5),
                          width: 2,
                        ),
                      ),
                      child: _hasSelectedImage
                          ? ClipOval(
                              child: _imageUrl != null
                                  ? Image.network(
                                      _imageUrl!,
                                      fit: BoxFit.cover,
                                    )
                                  : Icon(
                                      Icons.store,
                                      size: 60,
                                      color: _primaryColor,
                                    ),
                            )
                          : _storeNameController.text.isNotEmpty
                              ? Center(
                                  child: Text(
                                    _getInitials(_storeNameController.text),
                                    style: TextStyle(
                                      fontSize: 40,
                                      fontWeight: FontWeight.bold,
                                      color: _primaryColor,
                                    ),
                                  ),
                                )
                              : Icon(
                                  Icons.add_a_photo,
                                  size: 40,
                                  color: _primaryColor,
                                ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Texte pour changer l'image
                Center(
                  child: Text(
                    'Toucher pour changer le logo',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Champ nom de la boutique
                TextFormField(
                  controller: _storeNameController,
                  decoration: InputDecoration(
                    labelText: 'Nom de la boutique',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.store),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Veuillez entrer un nom de boutique';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    setState(() {
                      // Générer automatiquement un code de boutique basé sur le nom
                      if (_storeCodeController.text.isEmpty) {
                        _storeCodeController.text = _generateStoreCode(value);
                      }
                    });
                  },
                ),
                
                const SizedBox(height: 20),
                
                // Champ description de la boutique
                TextFormField(
                  controller: _storeDescriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description de la boutique',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.description),
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Veuillez entrer une description';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 20),
                
                // Champ code de la boutique
                TextFormField(
                  controller: _storeCodeController,
                  decoration: InputDecoration(
                    labelText: 'Code de la boutique',
                    hintText: 'Ex: ma_boutique_123',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.code),
                    helperText: 'Code unique pour identifier votre boutique',
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-z0-9_]')),
                  ],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Veuillez entrer un code de boutique';
                    }
                    if (value.length < 3) {
                      return 'Le code doit contenir au moins 3 caractères';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 30),
                
                // Section des couleurs du thème
                const Text(
                  'Apparence de la boutique',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: 15),
                
                // Sélection de thème de couleurs
                _buildThemeSelector(),
                
                const SizedBox(height: 20),
                
                // Section d'aperçu
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Aperçu du thème',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 15),
                      // Simulation d'une interface d'application
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.2),
                              blurRadius: 5,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Barre d'app
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: _primaryColor,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(8),
                                  topRight: Radius.circular(8),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.store, color: Colors.white, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _storeNameController.text.isEmpty 
                                          ? 'Ma Boutique' 
                                          : _storeNameController.text,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Icon(Icons.more_vert, color: Colors.white, size: 18),
                                ],
                              ),
                            ),
                            // Contenu
                            Container(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Boutons d'action
                                  Row(
                                    children: [
                                      // Bouton principal
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () {},
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: _primaryColor,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(vertical: 8),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                          ),
                                          child: const Text('Ventes'),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // Bouton secondaire
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () {},
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: _secondaryColor,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(vertical: 8),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                          ),
                                          child: const Text('Produits'),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  // Éléments avec accent
                                  Row(
                                    children: [
                                      Chip(
                                        label: const Text('Nouveau'),
                                        backgroundColor: _accentColor,
                                        labelStyle: const TextStyle(color: Colors.white, fontSize: 12),
                                        padding: EdgeInsets.zero,
                                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      const SizedBox(width: 8),
                                      Chip(
                                        label: const Text('Populaire'),
                                        backgroundColor: _accentColor.withOpacity(0.7),
                                        labelStyle: const TextStyle(color: Colors.white, fontSize: 12),
                                        padding: EdgeInsets.zero,
                                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                
                // Section des mini-utilisateurs
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Gestion des utilisateurs',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Ajoutez des utilisateurs à votre boutique avec différents rôles et permissions (vendeurs, caissiers, etc.).',
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          // Icône utilisateur
                          CircleAvatar(
                            backgroundColor: _primaryColor.withOpacity(0.2),
                            child: Icon(
                              Icons.person_add,
                              color: _primaryColor,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Texte
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ajouter des vendeurs, caissiers et gestionnaires',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[800],
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Contrôlez les accès et permissions de chaque utilisateur',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      // Bouton pour accéder à la gestion des mini-utilisateurs
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _storeId.isEmpty
                              ? null // Désactivé si la boutique n'est pas encore créée
                              : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => SubUsersScreen(
                                        storeId: _storeId,
                                        storeName: _storeNameController.text,
                                        primaryColor: _primaryColor,
                                        secondaryColor: _secondaryColor,
                                        accentColor: _accentColor,
                                      ),
                                    ),
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryColor,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey[300],
                            disabledForegroundColor: Colors.grey[600],
                          ),
                          icon: const Icon(Icons.people),
                          label: Text(_storeId.isEmpty
                              ? 'Disponible après création'
                              : 'Gérer les utilisateurs'),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Bouton de création de boutique
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _saveStore,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                      shadowColor: _primaryColor.withOpacity(0.5),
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
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.store),
                              SizedBox(width: 10),
                              Text(
                                'Créer ma boutique',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                
                // Note de bas de page
                const SizedBox(height: 15),
                Center(
                  child: Text(
                    'Vous pourrez modifier ces paramètres plus tard',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Sélecteur de thème de couleurs
  Widget _buildThemeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Thèmes de couleurs professionnels',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _colorThemes.length + 1, // +1 pour l'option personnalisée
            itemBuilder: (context, index) {
              // Option de couleurs personnalisées
              if (index == _colorThemes.length) {
                return GestureDetector(
                  onTap: () {
                    _showCustomColorPicker();
                  },
                  child: Container(
                    width: 80,
                    margin: const EdgeInsets.only(right: 15),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _selectedThemeIndex == -1 ? Colors.green : Colors.grey[300]!,
                        width: 2,
                      ),
                      color: Colors.white,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.color_lens,
                          size: 30,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Personnaliser',
                          style: TextStyle(fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                        if (_selectedThemeIndex == -1)
                          const Padding(
                            padding: EdgeInsets.only(top: 5),
                            child: Icon(
                              Icons.check_circle,
                              size: 18,
                              color: Colors.green,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }
              
              // Thèmes prédéfinis
              final theme = _colorThemes[index];
              final isSelected = index == _selectedThemeIndex;
              
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedThemeIndex = index;
                  });
                },
                child: Container(
                  width: 80,
                  margin: const EdgeInsets.only(right: 15),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? theme['accent']! : Colors.transparent,
                      width: 2,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: theme['accent']!.withOpacity(0.3),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: 30,
                        decoration: BoxDecoration(
                          color: theme['primary'],
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(10),
                            topRight: Radius.circular(10),
                          ),
                        ),
                      ),
                      Container(
                        height: 20,
                        color: theme['secondary'],
                      ),
                      Container(
                        height: 10,
                        decoration: BoxDecoration(
                          color: theme['accent'],
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(10),
                            bottomRight: Radius.circular(10),
                          ),
                        ),
                      ),
                      if (isSelected)
                        const Padding(
                          padding: EdgeInsets.only(top: 5),
                          child: Icon(
                            Icons.check_circle,
                            size: 18,
                            color: Colors.green,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (_selectedThemeIndex == -1) // Afficher les sélecteurs de couleurs personnalisées
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Personnaliser les couleurs',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildColorSelector(
                      'Principale',
                      _customPrimaryColor,
                      (color) => setState(() => _customPrimaryColor = color),
                    ),
                    _buildColorSelector(
                      'Secondaire',
                      _customSecondaryColor,
                      (color) => setState(() => _customSecondaryColor = color),
                    ),
                    _buildColorSelector(
                      'Accent',
                      _customAccentColor,
                      (color) => setState(() => _customAccentColor = color),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
  
  // Afficher le sélecteur de couleurs personnalisées
  void _showCustomColorPicker() {
    setState(() {
      _selectedThemeIndex = -1; // -1 indique des couleurs personnalisées
    });
  }
  
  // Afficher une boîte de dialogue pour demander si l'utilisateur veut ajouter des mini-utilisateurs
  void _showAddUsersPrompt() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Boutique créée avec succès!'),
        content: const Text(
          'Voulez-vous ajouter des utilisateurs à votre boutique maintenant? '  
          'Vous pourrez les ajouter plus tard si vous préférez.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (route) => false,
              );
            },
            child: const Text('Plus tard'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SubUsersScreen(
                    storeId: _storeId,
                    storeName: _storeNameController.text,
                    primaryColor: _primaryColor,
                    secondaryColor: _secondaryColor,
                    accentColor: _accentColor,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
            ),
            child: const Text('Ajouter maintenant'),
          ),
        ],
      ),
    );
  }
  
  // Sélecteur de couleur individuelle
  Widget _buildColorSelector(
    String label,
    Color currentColor,
    Function(Color) onColorChanged,
  ) {
    // Options de couleurs prédéfinies
    final colorOptions = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.purple,
      Colors.orange,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
      Colors.amber,
      Colors.cyan,
      Colors.deepPurple,
      Colors.lightBlue,
      Colors.lime,
      Colors.brown,
      Colors.blueGrey,
    ];

    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('Choisir la couleur $label'),
                content: SizedBox(
                  width: 300,
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: colorOptions.map((color) {
                      return GestureDetector(
                        onTap: () {
                          onColorChanged(color);
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.grey[300]!,
                              width: 2,
                            ),
                          ),
                          child: color.value == currentColor.value
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            );
          },
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: currentColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.grey[300]!,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: currentColor.withOpacity(0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
