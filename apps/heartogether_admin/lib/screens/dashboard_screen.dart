import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/admin_theme.dart';
import '../services/admin_firebase_service.dart';
import '../services/auth_service.dart';
import '../models/admin_models.dart';
import '../widgets/admin_widgets.dart';

class NavigationItem {
  final String title;
  final IconData icon;
  final String route;

  NavigationItem(this.title, this.icon, this.route);
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  
  final List<NavigationItem> _navigationItems = [
    NavigationItem('Dashboard', Icons.dashboard, '/dashboard'),
    NavigationItem('Users', Icons.people, '/users'),
    NavigationItem('Matches', Icons.favorite, '/matches'),
    NavigationItem('Posts', Icons.forum, '/posts'),
    NavigationItem('Reports', Icons.report, '/reports'),
    NavigationItem('Analytics', Icons.analytics, '/analytics'),
    NavigationItem('Settings', Icons.settings, '/settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = AdminTheme.isDesktop(context);
    
    if (isDesktop) {
      return _buildDesktopLayout();
    } else {
      return _buildMobileLayout();
    }
  }

  Widget _buildLogoutButton() {
    return PopupMenuButton<String>(
      icon: CircleAvatar(
        backgroundColor: AdminTheme.primaryColor.withValues(alpha: 0.1),
        child: Icon(
          Icons.person,
          color: AdminTheme.primaryColor,
          size: 20,
        ),
      ),
      onSelected: (value) async {
        if (value == 'logout') {
          await _handleLogout();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'profile',
          child: Row(
            children: [
              Icon(Icons.person, color: AdminTheme.primaryColor, size: 20),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AdminAuthService.currentUser?.displayName ?? 'Admin',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    AdminAuthService.currentUser?.email ?? 'admin@heartogether.com',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout, color: Colors.red, size: 20),
              SizedBox(width: 12),
              Text(
                'Logout',
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _handleLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout == true && mounted) {
      try {
        await AdminAuthService.signOut();
        if (mounted) {
          context.go('/login');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Logout failed: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Widget _buildDesktopLayout() {
    return Scaffold(
      backgroundColor: AdminTheme.lightGray,
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: AdminTheme.backgroundGradient,
              ),
              child: _buildMainContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      backgroundColor: AdminTheme.lightGray,
      appBar: _buildAppBar(),
      drawer: _buildDrawer(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AdminTheme.backgroundGradient,
        ),
        child: _buildMainContent(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'HearTogether Admin',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: AdminTheme.black,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: AdminTheme.white,
      foregroundColor: AdminTheme.black,
      elevation: 2,
      shadowColor: AdminTheme.black.withValues(alpha: 0.1),
      actions: [
        _buildLogoutButton(),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: AdminTheme.primaryGradient,
        ),
        child: Column(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: AdminTheme.lightGradient,
              ),
              child: const Column(
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _navigationItems.length,
                itemBuilder: (context, index) {
                  final item = _navigationItems[index];
                  return ListTile(
                    leading: Icon(item.icon, color: Colors.white),
                    title: Text(item.title, style: const TextStyle(color: Colors.white)),
                    selected: _selectedIndex == index,
                    selectedTileColor: Colors.white.withValues(alpha: 0.1),
                    onTap: () {
                      setState(() => _selectedIndex = index);
                      context.go(item.route);
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
            // Admin info and logout section for mobile
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Divider(color: Colors.white24),
                  // Admin info section
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          radius: 16,
                          child: Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AdminAuthService.currentUser?.displayName ?? 'Admin',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                AdminAuthService.currentUser?.email ?? 'admin@heartogether.com',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.white70),
                    title: const Text('Logout', style: TextStyle(color: Colors.white70)),
                    dense: true,
                    onTap: () {
                      Navigator.pop(context); // Close drawer first
                      _handleLogout();
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 280,
      decoration: const BoxDecoration(
        gradient: AdminTheme.primaryGradient,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            child: const Column(
              children: [
                Icon(Icons.admin_panel_settings, size: 48, color: Colors.white),
                SizedBox(height: 12),
                Text(
                  'HearTogether',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Admin Panel',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white24),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _navigationItems.length,
              itemBuilder: (context, index) {
                final item = _navigationItems[index];
                final isSelected = _selectedIndex == index;
                
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: isSelected ? Colors.white.withValues(alpha: 0.15) : null,
                  ),
                  child: ListTile(
                    leading: Icon(
                      item.icon, 
                      color: isSelected ? Colors.white : Colors.white70,
                      size: 24,
                    ),
                    title: Text(
                      item.title,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    onTap: () {
                      setState(() => _selectedIndex = index);
                      context.go(item.route);
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Divider(color: Colors.white24),
                // Admin info section
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        radius: 16,
                        child: Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AdminAuthService.currentUser?.displayName ?? 'Admin',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              AdminAuthService.currentUser?.email ?? 'admin@heartogether.com',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.white70),
                  title: const Text('Logout', style: TextStyle(color: Colors.white70)),
                  dense: true,
                  onTap: _handleLogout,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPageHeader(),
                const SizedBox(height: 24),
                _buildAnalyticsOverview(),
                const SizedBox(height: 32),
                _buildRecentActivity(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPageHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dashboard Overview',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AdminTheme.lividBrown,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Monitor and manage your HearTogether community',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AdminTheme.buccaneer.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          onPressed: () => setState(() {}),
          icon: const Icon(Icons.refresh),
          label: const Text('Refresh'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AdminTheme.cadillac,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticsOverview() {
    return FutureBuilder<AdminAnalytics>(
      future: AdminFirebaseService.getAnalytics(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const AdminLoadingWidget(message: 'Loading analytics...');
        }
        
        if (snapshot.hasError) {
          return Container(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Error loading analytics: ${snapshot.error}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }
        
        final analytics = snapshot.data ?? AdminAnalytics(
          totalUsers: 0,
          activeUsers: 0,
          newUsersToday: 0,
          totalMatches: 0,
          totalPosts: 0,
          pendingReports: 0,
          verifiedUsers: 0,
          usersByGender: <String, int>{},
          usersByHearingStatus: <String, int>{},
          usersByLocation: <String, int>{},
        );
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Key Metrics',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: AdminTheme.lividBrown,
              ),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 1200;
                final isMedium = constraints.maxWidth > 800;
                final cardCount = isWide ? 4 : (isMedium ? 3 : 2);
                
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: cardCount,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: isWide ? 3.5 : (isMedium ? 2.8 : 2.5),
                  children: [
                    _buildStatsCard(
                      'Total Users', 
                      analytics.totalUsers.toString(), 
                      Icons.people,
                      AdminTheme.primaryGradient,
                      '+${analytics.newUsersToday} today',
                    ),
                    _buildStatsCard(
                      'Active Matches', 
                      analytics.totalMatches.toString(), 
                      Icons.favorite,
                      const LinearGradient(
                        colors: [AdminTheme.cadillac, AdminTheme.goldenGrass],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      'Active connections',
                    ),
                    _buildStatsCard(
                      'Community Posts', 
                      analytics.totalPosts.toString(), 
                      Icons.forum,
                      AdminTheme.lightGradient,
                      'User content',
                    ),
                    _buildStatsCard(
                      'Pending Reports', 
                      analytics.pendingReports.toString(), 
                      Icons.report,
                      const LinearGradient(
                        colors: [AdminTheme.buccaneer, AdminTheme.lividBrown],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      'Need attention',
                    ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatsCard(String title, String value, IconData icon, LinearGradient gradient, String trend) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: AdminTheme.cardGradient,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AdminTheme.champagne, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: AdminTheme.lividBrown.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AdminTheme.lividBrown,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    color: AdminTheme.buccaneer.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Text(
            trend,
            style: TextStyle(
              fontSize: 10,
              color: trend.startsWith('+') ? Colors.green : AdminTheme.buccaneer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildRecentActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Activity',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: AdminTheme.lividBrown,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AdminTheme.cardGradient,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AdminTheme.champagne, width: 1),
            boxShadow: [
              BoxShadow(
                color: AdminTheme.lividBrown.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildActivityItem(
                'New user registration',
                'John Doe joined the community',
                Icons.person_add,
                '2 minutes ago',
              ),
              const Divider(),
              _buildActivityItem(
                'Match created',
                'Sarah and Mike connected',
                Icons.favorite,
                '15 minutes ago',
              ),
              const Divider(),
              _buildActivityItem(
                'Report submitted',
                'Inappropriate content reported',
                Icons.report,
                '1 hour ago',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActivityItem(String title, String description, IconData icon, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AdminTheme.cadillac.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AdminTheme.cadillac, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AdminTheme.lividBrown,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    color: AdminTheme.buccaneer.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(
              color: AdminTheme.buccaneer.withValues(alpha: 0.6),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
