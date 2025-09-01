import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/sample_data_service.dart';
import '../../services/match_service.dart';

class FirebaseTestScreen extends ConsumerStatefulWidget {
  const FirebaseTestScreen({super.key});

  @override
  ConsumerState<FirebaseTestScreen> createState() => _FirebaseTestScreenState();
}

class _FirebaseTestScreenState extends ConsumerState<FirebaseTestScreen> {
  final AuthService _authService = AuthService();
  final SampleDataService _sampleDataService = SampleDataService();
  final MatchService _matchService = MatchService();
  
  bool _isLoading = false;
  String _status = 'Ready to test Firebase connection';

  void _updateStatus(String message) {
    setState(() {
      _status = message;
    });
  }

  Future<void> _testFirebaseConnection() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _updateStatus('Testing Firebase connection...');
      
      // Test authentication state
      final user = _authService.currentUser;
      if (user != null) {
        _updateStatus('✅ Firebase connected. User: ${user.email}');
      } else {
        _updateStatus('⚠️ Firebase connected but no user signed in');
      }
      
    } catch (e) {
      _updateStatus('❌ Firebase connection failed: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testEmailSignUp() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _updateStatus('Testing email sign up...');
      
      final email = 'test${DateTime.now().millisecondsSinceEpoch}@example.com';
      const password = 'testpassword123';
      
      final credential = await _authService.signUpEmail(email, password);
      _updateStatus('✅ Email sign up successful: ${credential.user?.email}');
      
    } catch (e) {
      _updateStatus('❌ Email sign up failed: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _populateSampleData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _updateStatus('Populating sample data...');
      await _sampleDataService.populateSampleUsers();
      _updateStatus('✅ Sample data populated successfully!');
      
    } catch (e) {
      _updateStatus('❌ Failed to populate sample data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testProfileDiscovery() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _updateStatus('Testing profile discovery...');
      
      final profiles = await _matchService.getDiscoverableProfiles().first;
      _updateStatus('✅ Found ${profiles.length} discoverable profiles');
      
    } catch (e) {
      _updateStatus('❌ Profile discovery failed: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _clearSampleData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _updateStatus('Clearing sample data...');
      await _sampleDataService.clearSampleData();
      _updateStatus('✅ Sample data cleared successfully!');
      
    } catch (e) {
      _updateStatus('❌ Failed to clear sample data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _signOut() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _updateStatus('Signing out...');
      await _authService.signOut();
      _updateStatus('✅ Signed out successfully');
      
    } catch (e) {
      _updateStatus('❌ Sign out failed: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: const Text(
          'Firebase Test',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.primaryGradient,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Status Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.white, AppTheme.champagne],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.lividBrown.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.info_outline,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Status',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.lividBrown,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _status,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.buccaneer,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Current User Info
              StreamBuilder<User?>(
                stream: _authService.authState(),
                builder: (context, snapshot) {
                  final user = snapshot.data;
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: user != null ? AppTheme.goldenGrass.withValues(alpha: 0.1) : AppTheme.buccaneer.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: user != null ? AppTheme.goldenGrass : AppTheme.buccaneer,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          user != null ? Icons.person : Icons.person_outline,
                          color: user != null ? AppTheme.goldenGrass : AppTheme.buccaneer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            user != null ? 'Signed in as: ${user.email}' : 'Not signed in',
                            style: TextStyle(
                              color: user != null ? AppTheme.goldenGrass : AppTheme.buccaneer,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              
              // Test Buttons
              Expanded(
                child: ListView(
                  children: [
                    _TestButton(
                      title: 'Test Firebase Connection',
                      subtitle: 'Check if Firebase is properly configured',
                      icon: Icons.cloud_outlined,
                      onPressed: _isLoading ? null : _testFirebaseConnection,
                      gradient: AppTheme.primaryGradient,
                    ),
                    const SizedBox(height: 12),
                    
                    _TestButton(
                      title: 'Test Email Sign Up',
                      subtitle: 'Create a test user account',
                      icon: Icons.person_add_outlined,
                      onPressed: _isLoading ? null : _testEmailSignUp,
                      gradient: AppTheme.goldGradient,
                    ),
                    const SizedBox(height: 12),
                    
                    _TestButton(
                      title: 'Populate Sample Data',
                      subtitle: 'Add sample user profiles to database',
                      icon: Icons.people_outlined,
                      onPressed: _isLoading ? null : _populateSampleData,
                      gradient: const LinearGradient(
                        colors: [AppTheme.cadillac, AppTheme.goldenGrass],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    _TestButton(
                      title: 'Test Profile Discovery',
                      subtitle: 'Check if profiles can be loaded',
                      icon: Icons.search_outlined,
                      onPressed: _isLoading ? null : _testProfileDiscovery,
                      gradient: const LinearGradient(
                        colors: [AppTheme.buccaneer, AppTheme.lividBrown],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    _TestButton(
                      title: 'Clear Sample Data',
                      subtitle: 'Remove all sample profiles',
                      icon: Icons.delete_outline,
                      onPressed: _isLoading ? null : _clearSampleData,
                      gradient: const LinearGradient(
                        colors: [Colors.red, Colors.redAccent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    _TestButton(
                      title: 'Sign Out',
                      subtitle: 'Sign out current user',
                      icon: Icons.logout_outlined,
                      onPressed: _isLoading ? null : _signOut,
                      gradient: const LinearGradient(
                        colors: [AppTheme.lividBrown, AppTheme.buccaneer],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ],
                ),
              ),
              
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.cadillac,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TestButton extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onPressed;
  final LinearGradient gradient;

  const _TestButton({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onPressed,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lividBrown.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.white, AppTheme.champagne],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.lividBrown,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.buccaneer.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: AppTheme.buccaneer.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
