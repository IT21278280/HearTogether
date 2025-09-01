import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../../l10n/strings.dart';
import '../../main.dart';
import '../../theme/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../../models/user_profile.dart';
import '../debug/firebase_test_screen.dart';
import '../notifications/notifications_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(langProvider);
    final l = L(lang);
    final authService = AuthService();
    final userService = UserService();
    
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: authService.authState(),
        builder: (context, authSnapshot) {
          if (!authSnapshot.hasData) {
            return const Center(child: Text('Please sign in to view profile'));
          }

          final user = authSnapshot.data!;
          
          return StreamBuilder<UserProfile?>(
            stream: userService.getUserProfile(user.uid),
            builder: (context, profileSnapshot) {
              if (profileSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final userProfile = profileSnapshot.data;
              
              return Container(
                decoration: const BoxDecoration(
                  gradient: AppTheme.backgroundGradient,
                ),
                child: CustomScrollView(
                  slivers: [
                    // Custom App Bar with Gradient
                    SliverAppBar(
                      expandedHeight: 120,
                      floating: false,
                      pinned: true,
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      actions: [
                        IconButton(
                          icon: const Icon(Icons.logout, color: AppTheme.lividBrown),
                          onPressed: () async {
                            try {
                              await authService.signOut();
                              if (context.mounted) {
                                context.go('/');
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Logout failed: ${e.toString()}'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                        ),
                      ],
                      flexibleSpace: FlexibleSpaceBar(
                        title: Text(
                          l.t('profile'),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppTheme.lividBrown,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                  ),
                ),
              ),
            ),
            
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Enhanced Profile Header
                    Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Colors.white, AppTheme.champagne],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.lividBrown.withValues(alpha: 0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            // Profile Avatar with Gold Ring
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppTheme.goldGradient,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.goldenGrass.withValues(alpha: 0.3),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Container(
                                margin: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                ),
                                child: CircleAvatar(
                                  radius: 56,
                                  backgroundColor: AppTheme.cream,
                                  backgroundImage: userProfile?.photoURL.isNotEmpty == true 
                                    ? NetworkImage(userProfile!.photoURL) 
                                    : null,
                                  child: userProfile?.photoURL.isEmpty != false 
                                    ? const Icon(
                                        Icons.person,
                                        size: 60,
                                        color: AppTheme.cadillac,
                                      )
                                    : null,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            
                            // User Name and Status
                            Text(
                              userProfile?.displayName.isNotEmpty == true 
                                ? userProfile!.displayName
                                : user.displayName ?? user.email?.split('@')[0] ?? 'User',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: AppTheme.lividBrown,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              userProfile != null && userProfile.location.isNotEmpty 
                                ? '${userProfile.age > 0 ? "${userProfile.age} • " : ""}${userProfile.location}'
                                : user.email ?? '',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: AppTheme.buccaneer.withValues(alpha: 0.8),
                              ),
                            ),
                            const SizedBox(height: 8),
                            
                            // Verification Badge
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: user.emailVerified ? AppTheme.goldGradient : 
                                  const LinearGradient(colors: [Colors.grey, Colors.grey]),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    user.emailVerified ? Icons.verified : Icons.pending,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    user.emailVerified ? 'Verified Profile' : 'Pending Verification',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            
                            // Status Chips
                            const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _StatusChip(
                                  icon: Icons.verified,
                                  label: 'Verified',
                                  color: AppTheme.goldenGrass,
                                ),
                                SizedBox(width: 12),
                                _StatusChip(
                                  icon: Icons.favorite,
                                  label: 'Premium',
                                  color: AppTheme.cadillac,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Profile Options with Enhanced Design
                    _ProfileOptionCard(
                      icon: Icons.verified_user,
                      title: l.t('verified_profile'),
                      subtitle: 'Upload NIC to verify',
                      gradient: AppTheme.goldGradient,
                      onTap: () async {
                        final result = await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => EditProfileScreen(userProfile: userProfile),
                          ),
                        );
                        if (result != null) {
                          // Profile was updated, the StreamBuilder will automatically refresh
                        }
                      },
                    ),
                    
                    _ProfileOptionCard(
                      icon: Icons.language,
                      title: l.t('languages'),
                      subtitle: 'Sinhala, English',
                      gradient: AppTheme.primaryGradient,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Language settings coming soon!')),
                        );
                      },
                    ),
                    
                    _ProfileOptionCard(
                      icon: Icons.hearing,
                      title: l.t('hearing_level'),
                      subtitle: 'Moderate',
                      gradient: const LinearGradient(
                        colors: [AppTheme.buccaneer, AppTheme.lividBrown],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Hearing level settings coming soon!')),
                        );
                      },
                    ),
                    
                    _ProfileOptionCard(
                      icon: Icons.favorite,
                      title: 'Preferences',
                      subtitle: 'Age, location, interests',
                      gradient: const LinearGradient(
                        colors: [AppTheme.cadillac, AppTheme.goldenGrass],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Preferences screen coming soon!')),
                        );
                      },
                    ),
                    
                    _ProfileOptionCard(
                      icon: Icons.notifications,
                      title: 'Notifications',
                      subtitle: 'Manage your notifications',
                      gradient: const LinearGradient(
                        colors: [AppTheme.ronchi, AppTheme.goldenGrass],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const NotificationsScreen(),
                          ),
                        );
                      },
                    ),
                    
                    _ProfileOptionCard(
                      icon: Icons.help,
                      title: 'Help & Support',
                      subtitle: 'FAQs and contact support',
                      gradient: AppTheme.primaryGradient,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Help screen coming soon!')),
                        );
                      },
                    ),
                    
                    _ProfileOptionCard(
                      icon: Icons.settings,
                      title: l.t('settings_privacy'),
                      subtitle: 'Privacy and account settings',
                      gradient: const LinearGradient(
                        colors: [AppTheme.lividBrown, AppTheme.buccaneer],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      onTap: () {
                        context.push('/settings');
                      },
                    ),
                    
                    _ProfileOptionCard(
                      icon: Icons.info,
                      title: 'About',
                      subtitle: 'App version and information',
                      gradient: AppTheme.goldGradient,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('About screen coming soon!')),
                        );
                      },
                    ),
                    
                    // Debug option (only in debug mode)
                    if (const bool.fromEnvironment('dart.vm.product') == false)
                      _ProfileOptionCard(
                        icon: Icons.bug_report,
                        title: 'Firebase Test (Debug)',
                        subtitle: 'Test Firebase connection and data',
                        gradient: const LinearGradient(
                          colors: [Colors.purple, Colors.deepPurple],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const FirebaseTestScreen(),
                            ),
                          );
                        },
                      ),
                    
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
            },
          );
        },
      ),
    );
  }
}

// Custom Status Chip Widget
class _StatusChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatusChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Profile Option Card Widget
class _ProfileOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final LinearGradient gradient;
  final VoidCallback onTap;

  const _ProfileOptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lividBrown.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.white, AppTheme.champagne],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: gradient,
                      borderRadius: BorderRadius.circular(16),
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
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.buccaneer.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.champagne,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.chevron_right,
                      color: AppTheme.cadillac,
                      size: 20,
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
