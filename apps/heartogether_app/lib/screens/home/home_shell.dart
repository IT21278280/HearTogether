import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../match/discover_screen.dart';
import '../chat/chat_list_screen.dart';
import '../community/community_screen.dart';
import '../match/matches_screen.dart';
import '../profile/profile_screen.dart';
import '../debug/firebase_test_screen.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  late PageController _pageController;
  
  // Lazy-loaded pages for better memory management
  late final Map<int, Widget> _pages = {
    0: const DiscoverScreen(),
    1: const ChatListScreen(), 
    2: const CommunityScreen(),
    3: const MatchesScreen(),
  };

  final List<String> _titles = [
    'Discover',
    'Chats',
    'Community',
    'Matches',
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (_selectedIndex == index) return; // Prevent unnecessary rebuilds
    
    setState(() {
      _selectedIndex = index;
    });
    
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 200), // Faster animation
      curve: Curves.easeOut,
    );
    
    // Haptic feedback for better UX
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.lividBrown.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // App Logo (long press for debug)
                    GestureDetector(
                      onLongPress: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const FirebaseTestScreen(),
                          ),
                        );
                      },
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.favorite,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // Title
                    Expanded(
                      child: Text(
                        _titles[_selectedIndex],
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.lividBrown,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    
                    // Profile Icon
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.champagne,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.person_outline,
                          color: AppTheme.lividBrown,
                        ),
                        onPressed: () {
                          // Navigate to profile
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const ProfileScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    
                    // Notification Icon
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.champagne,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        icon: Stack(
                          children: [
                            const Icon(
                              Icons.notifications_outlined,
                              color: AppTheme.lividBrown,
                            ),
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppTheme.cadillac,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                        onPressed: () {
                          // Navigate to notifications
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Notifications coming soon')),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              
              // Page Content
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _selectedIndex = index;
                    });
                  },
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    return _pages[index] ?? const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      
      // Enhanced Bottom Navigation Bar
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppTheme.lividBrown.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onItemTapped,
            backgroundColor: Colors.transparent,
            elevation: 0,
            indicatorColor: AppTheme.cadillac.withValues(alpha: 0.2),
            surfaceTintColor: Colors.transparent,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              NavigationDestination(
                icon: Icon(
                  Icons.favorite_outline,
                  color: _selectedIndex == 0 ? AppTheme.cadillac : AppTheme.buccaneer.withValues(alpha: 0.6),
                ),
                selectedIcon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.favorite,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                label: 'Discover',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.chat_bubble_outline,
                  color: _selectedIndex == 1 ? AppTheme.cadillac : AppTheme.buccaneer.withValues(alpha: 0.6),
                ),
                selectedIcon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.chat_bubble,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                label: 'Chats',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.groups_2_outlined,
                  color: _selectedIndex == 2 ? AppTheme.cadillac : AppTheme.buccaneer.withValues(alpha: 0.6),
                ),
                selectedIcon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.groups_2,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                label: 'Community',
              ),
              NavigationDestination(
                icon: Icon(
                  Icons.people_outline,
                  color: _selectedIndex == 3 ? AppTheme.cadillac : AppTheme.buccaneer.withValues(alpha: 0.6),
                ),
                selectedIcon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.people,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                label: 'Matches',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
