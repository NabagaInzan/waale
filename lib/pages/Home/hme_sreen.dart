import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:traning_app/Service/auth_serice.dart';
import 'package:traning_app/pages/auth/login_screen.dart';
import 'package:traning_app/widgets/snack_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final supabase = Supabase.instance.client;
  final AuthService _authService = AuthService();
  bool _isLoading = true;
  Map<String, dynamic>? _storeData;
  
  @override
  void initState() {
    super.initState();
    _loadStoreData();
  }
  
  Future<void> _loadStoreData() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        // Not logged in, redirect to login
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
        return;
      }
      
      // Fetch store data
      final storeData = await supabase
          .from('stores')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();
      
      if (mounted) {
        setState(() {
          _storeData = storeData;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        showSnackBar(context, 'Error loading store data');
      }
    }
  }
  
  Future<void> _logout() async {
    try {
      await _authService.logout(context);
    } catch (e) {
      if (mounted) {
        showSnackBar(context, 'Error logging out');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get primary color from store data or use default
    Color primaryColor = Colors.blue;
    if (_storeData != null && _storeData!.containsKey('primary_color')) {
      try {
        final colorValue = int.parse(_storeData!['primary_color']);
        primaryColor = Color(colorValue);
      } catch (_) {}
    }
    
    return Scaffold(
      appBar: AppBar(
        title: Text(_storeData?['name'] ?? 'My Store'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _storeData == null
              ? _buildNoStoreView()
              : _buildStoreView(),
      floatingActionButton: _storeData != null
          ? FloatingActionButton(
              onPressed: () {
                // Add product or inventory action
                showSnackBar(context, 'Add product feature coming soon!');
              },
              backgroundColor: primaryColor,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
  
  Widget _buildNoStoreView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.store_outlined,
            size: 80,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          const Text(
            'No Store Found',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'You need to set up your store first',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _logout,
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStoreView() {
    // Get colors from store data
    Color primaryColor = Colors.blue;
    Color secondaryColor = Colors.blueAccent;
    Color accentColor = Colors.orange;
    
    if (_storeData != null) {
      try {
        if (_storeData!.containsKey('primary_color')) {
          primaryColor = Color(int.parse(_storeData!['primary_color']));
        }
        if (_storeData!.containsKey('secondary_color')) {
          secondaryColor = Color(int.parse(_storeData!['secondary_color']));
        }
        if (_storeData!.containsKey('accent_color')) {
          accentColor = Color(int.parse(_storeData!['accent_color']));
        }
      } catch (_) {}
    }
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Store header card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    primaryColor,
                    primaryColor.withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  // Store logo/icon
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: _storeData?['logo_url'] != null
                        ? ClipOval(
                            child: Image.network(
                              _storeData!['logo_url'],
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.store,
                                size: 40,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          )
                        : Icon(
                            Icons.store,
                            size: 40,
                            color: Colors.white.withOpacity(0.9),
                          ),
                  ),
                  const SizedBox(width: 16),
                  // Store info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _storeData?['name'] ?? 'My Store',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _storeData?['description'] ?? 'No description',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Dashboard section
          Text(
            'Dashboard',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          
          // Stats cards
          Row(
            children: [
              _buildStatCard(
                'Products',
                '0',
                Icons.inventory,
                primaryColor,
              ),
              const SizedBox(width: 16),
              _buildStatCard(
                'Sales',
                '0',
                Icons.attach_money,
                secondaryColor,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatCard(
                'Orders',
                '0',
                Icons.shopping_bag,
                accentColor,
              ),
              const SizedBox(width: 16),
              _buildStatCard(
                'Customers',
                '0',
                Icons.people,
                Colors.teal,
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Recent activity section
          Text(
            'Recent Activity',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          
          // Empty state for recent activity
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.history,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No recent activity',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your recent store activity will appear here',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: color),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
