import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/admin_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  
  @override
  Widget build(BuildContext context){
    final isDesktop = AdminTheme.isDesktop(context);
    final padding = AdminTheme.getResponsivePadding(context);
    final columns = AdminTheme.getResponsiveColumns(context);
    
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AdminTheme.backgroundGradient,
        ),
        child: CustomScrollView(
          slivers: [
            // Enhanced App Bar
            SliverAppBar(
              expandedHeight: isDesktop ? 200 : 160,
              floating: false,
              pinned: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  'HearTogether Admin',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: AdminTheme.primaryGradient,
                  ),
                  child: Stack(
                    children: [
                      // Decorative elements
                      Positioned(
                        right: -100,
                        top: -100,
                        child: Container(
                          width: 300,
                          height: 300,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey.withValues(alpha: 0.1),
                          ),
                        ),
                      ),
                      Positioned(
                        left: -50,
                        bottom: -50,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AdminTheme.buccaneer.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats Cards Section
                    Text(
                      'Overview',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Responsive Stats Grid
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth > AdminTheme.tabletBreakpoint) {
                          return const Row(
                            children: [
                              Expanded(child: _EnhancedStatsCard(
                                title: 'Total Users', 
                                value: '1,234', 
                                icon: Icons.people,
                                gradient: AdminTheme.primaryGradient,
                                trend: '+12%',
                              )),
                              SizedBox(width: 20),
                              Expanded(child: _EnhancedStatsCard(
                                title: 'Active Matches', 
                                value: '456', 
                                icon: Icons.favorite,
                                gradient: LinearGradient(
                                  colors: [AdminTheme.cadillac, AdminTheme.goldenGrass],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                trend: '+8%',
                              )),
                              SizedBox(width: 20),
                              Expanded(child: _EnhancedStatsCard(
                                title: 'Community Posts', 
                                value: '89', 
                                icon: Icons.forum,
                                gradient: AdminTheme.goldGradient,
                                trend: '+24%',
                              )),
                              SizedBox(width: 20),
                              Expanded(child: _EnhancedStatsCard(
                                title: 'Reports', 
                                value: '12', 
                                icon: Icons.report,
                                gradient: LinearGradient(
                                  colors: [AdminTheme.buccaneer, AdminTheme.lividBrown],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                trend: '-3%',
                              )),
                            ],
                          );
                        } else {
                          return const Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(child: _EnhancedStatsCard(
                                    title: 'Total Users', 
                                    value: '1,234', 
                                    icon: Icons.people,
                                    gradient: AdminTheme.primaryGradient,
                                    trend: '+12%',
                                  )),
                                  SizedBox(width: 16),
                                  Expanded(child: _EnhancedStatsCard(
                                    title: 'Active Matches', 
                                    value: '456', 
                                    icon: Icons.favorite,
                                    gradient: LinearGradient(
                                      colors: [AdminTheme.cadillac, AdminTheme.goldenGrass],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    trend: '+8%',
                                  )),
                                ],
                              ),
                              SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(child: _EnhancedStatsCard(
                                    title: 'Community Posts', 
                                    value: '89', 
                                    icon: Icons.forum,
                                    gradient: AdminTheme.goldGradient,
                                    trend: '+24%',
                                  )),
                                  SizedBox(width: 16),
                                  Expanded(child: _EnhancedStatsCard(
                                    title: 'Reports', 
                                    value: '12', 
                                    icon: Icons.report,
                                    gradient: LinearGradient(
                                      colors: [AdminTheme.buccaneer, AdminTheme.lividBrown],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    trend: '-3%',
                                  )),
                                ],
                              ),
                            ],
                          );
                        }
                      },
                    ),
                    
                    const SizedBox(height: 40),
                    
                    // Management Section
                    Text(
                      'Management',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Management Grid
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: columns,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      childAspectRatio: isDesktop ? 1.2 : 1.0,
                      children: const [
                        _EnhancedTile(
                          title: 'Users', 
                          icon: Icons.people, 
                          route: '/users',
                          gradient: AdminTheme.primaryGradient,
                          description: 'Manage user accounts',
                        ),
                        _EnhancedTile(
                          title: 'Community Posts', 
                          icon: Icons.forum, 
                          route: '/posts',
                          gradient: AdminTheme.goldGradient,
                          description: 'Moderate content',
                        ),
                        _EnhancedTile(
                          title: 'Reports', 
                          icon: Icons.report, 
                          route: '/reports',
                          gradient: LinearGradient(
                            colors: [AdminTheme.buccaneer, AdminTheme.lividBrown],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          description: 'Handle user reports',
                        ),
                        _EnhancedTile(
                          title: 'Analytics', 
                          icon: Icons.analytics, 
                          route: '/analytics',
                          gradient: LinearGradient(
                            colors: [AdminTheme.cadillac, AdminTheme.goldenGrass],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          description: 'View insights',
                        ),
                        _EnhancedTile(
                          title: 'Settings', 
                          icon: Icons.settings, 
                          route: '/settings',
                          gradient: LinearGradient(
                            colors: [AdminTheme.lividBrown, AdminTheme.buccaneer],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          description: 'App configuration',
                        ),
                        _EnhancedTile(
                          title: 'Backup', 
                          icon: Icons.backup, 
                          route: '/backup',
                          gradient: LinearGradient(
                            colors: [AdminTheme.ronchi, AdminTheme.goldenGrass],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          description: 'Data management',
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Enhanced Stats Card Widget for Admin Dashboard
class _EnhancedStatsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final LinearGradient gradient;
  final String trend;
  
  const _EnhancedStatsCard({
    required this.title, 
    required this.value, 
    required this.icon,
    required this.gradient,
    required this.trend,
  });
  
  @override
  Widget build(BuildContext context) {
    final isPositive = trend.startsWith('+');
    
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AdminTheme.lividBrown.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          decoration: BoxDecoration(
            gradient: AdminTheme.cardGradient,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: gradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(icon, color: Colors.white, size: 24),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isPositive 
                          ? Colors.green.withValues(alpha: 0.1) 
                          : Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        trend,
                        style: TextStyle(
                          color: isPositive ? Colors.green : Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  value, 
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: AdminTheme.lividBrown, 
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title, 
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AdminTheme.buccaneer.withValues(alpha: 0.8),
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

// Enhanced Tile Widget for Admin Dashboard
class _EnhancedTile extends StatelessWidget {
  final String title; 
  final IconData icon; 
  final String route;
  final LinearGradient gradient;
  final String description;
  
  const _EnhancedTile({
    required this.title, 
    required this.icon, 
    required this.route,
    required this.gradient,
    required this.description,
  });
  
  @override 
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AdminTheme.lividBrown.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go(route),
          borderRadius: BorderRadius.circular(24),
          child: Container(
            decoration: BoxDecoration(
              gradient: AdminTheme.cardGradient,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: gradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(icon, size: 32, color: Colors.white),
                  ),
                  const SizedBox(height: 16), 
                  Text(
                    title, 
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AdminTheme.buccaneer.withValues(alpha: 0.7),
                    ),
                    textAlign: TextAlign.center,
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
