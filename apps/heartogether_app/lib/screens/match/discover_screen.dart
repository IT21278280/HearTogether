import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../services/match_service.dart';
import '../../models/user_profile.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});
  
  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> with AutomaticKeepAliveClientMixin {
  late PageController _pageController;
  final _matchService = MatchService();
  List<UserProfile> _profiles = [];
  int _currentIndex = 0;
  bool _isLoading = false;
  final Set<String> _processingProfiles = {};

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.85);
    debugPrint('Loading user location...');
    _loadUserLocation();
    
    setState(() {
      _isLoading = true;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadUserLocation() async {
    try {
      await _matchService.updateUserLocation();
    } catch (e) {
      debugPrint('Location update failed: $e');
    }
  }

  Future<void> _handleLike(UserProfile profile) async {
    if (_processingProfiles.contains(profile.uid)) return;
    
    debugPrint('👍 Handling like for profile: ${profile.displayName} (${profile.uid})');
    
    setState(() {
      _processingProfiles.add(profile.uid);
    });
    
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        debugPrint('❌ User not authenticated');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please sign in to like profiles'),
              backgroundColor: Colors.orange,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        return;
      }

      debugPrint('🔄 Calling matchService.likeUser...');
      final isMatch = await _matchService.likeUser(profile.uid);
      debugPrint('✅ Like operation completed. Match: $isMatch');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isMatch ? 'It\'s a Match! 💕' : 'Liked! 👍'),
            backgroundColor: isMatch ? AppTheme.goldenGrass : AppTheme.cadillac,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 2),
          ),
        );
        _nextProfile();
      }
    } catch (e) {
      debugPrint('❌ Error in _handleLike: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to like profile. Please try again.'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _processingProfiles.remove(profile.uid);
        });
      }
    }
  }

  Future<void> _handleSkip(UserProfile profile) async {
    if (_processingProfiles.contains(profile.uid)) return;
    
    debugPrint('👎 Handling skip for profile: ${profile.displayName} (${profile.uid})');
    
    setState(() {
      _processingProfiles.add(profile.uid);
    });

    try {
      await _matchService.skipProfile(profile.uid);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Skipped! ⏭️'),
            backgroundColor: AppTheme.buccaneer,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 1),
          ),
        );
        _nextProfile();
      }
    } catch (e) {
      debugPrint('❌ Error in _handleSkip: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to skip profile. Please try again.'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _processingProfiles.remove(profile.uid);
        });
      }
    }
  }


  void _nextProfile() {
    if (_profiles.isEmpty) return;
    
    if (_currentIndex < _profiles.length - 1) {
      setState(() {
        _currentIndex++;
      });
      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentIndex,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No more profiles to show'),
            backgroundColor: AppTheme.buccaneer,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        leading: Container(
          margin: const EdgeInsets.only(left: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.tune, color: Colors.white),
            onPressed: () => context.push('/preferences'),
          ),
        ),
        title: const Text(
          'Discover',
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
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.favorite_border, color: Colors.white),
              onPressed: () => context.push('/liked-profiles'),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: StreamBuilder<User?>(
                  stream: FirebaseAuth.instance.authStateChanges(),
                  builder: (context, authSnapshot) {
                    if (!authSnapshot.hasData || authSnapshot.data == null) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: const BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.person_outline,
                                size: 64,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'Sign In Required',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppTheme.lividBrown,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Please sign in to discover and connect with people in your area.',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: AppTheme.buccaneer.withValues(alpha: 0.8),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: () {
                                context.go('/signin');
                              },
                              icon: const Icon(Icons.login),
                              label: const Text('Sign In'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.cadillac,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return StreamBuilder<List<UserProfile>>(
                      stream: _matchService.getDiscoverableProfiles(
                        maxDistance: 1000,
                        minAge: 18,
                        maxAge: 80,
                      ),
                      builder: (context, snapshot) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted && _isLoading && snapshot.connectionState != ConnectionState.waiting) {
                            setState(() {
                              _isLoading = false;
                            });
                          }
                        });

                        if (snapshot.connectionState == ConnectionState.waiting || _isLoading) {
                          return const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircularProgressIndicator(
                                  color: AppTheme.cadillac,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'Loading profiles...',
                                  style: TextStyle(
                                    color: AppTheme.lividBrown,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        if (snapshot.hasError) {
                          debugPrint('Error in discover screen: ${snapshot.error}');
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 64,
                                  color: AppTheme.buccaneer.withValues(alpha: 0.5),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Error loading profiles',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppTheme.buccaneer,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Please check your connection and try again',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppTheme.buccaneer.withValues(alpha: 0.7),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      _isLoading = true;
                                    });
                                    Future.delayed(const Duration(milliseconds: 500), () {
                                      if (mounted) {
                                        setState(() {
                                          _isLoading = false;
                                        });
                                      }
                                    });
                                  },
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Retry'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.cadillac,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        _profiles = snapshot.data ?? [];

                        if (_profiles.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: const BoxDecoration(
                                    gradient: AppTheme.primaryGradient,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.search,
                                    size: 64,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  'No Profiles Found',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: AppTheme.lividBrown,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'There are no profiles to discover right now.\nTry adjusting your preferences or check back later.',
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: AppTheme.buccaneer.withValues(alpha: 0.8),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    context.push('/preferences');
                                  },
                                  icon: const Icon(Icons.tune),
                                  label: const Text('Adjust Preferences'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.cadillac,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        if (_currentIndex >= _profiles.length && _profiles.isNotEmpty) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            setState(() {
                              _currentIndex = 0;
                            });
                            _pageController.animateToPage(
                              0,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          });
                        }

                        return PageView.builder(
                          controller: _pageController,
                          itemCount: _profiles.length,
                          physics: const BouncingScrollPhysics(),
                          onPageChanged: (index) {
                            if (index < _profiles.length) {
                              setState(() => _currentIndex = index);
                            }
                          },
                          itemBuilder: (context, index) {
                            if (index >= _profiles.length) return const SizedBox();
                            final profile = _profiles[index];

                            return GestureDetector(
                              onTap: () {
                                // Show profile details or do nothing
                              },
                              onHorizontalDragEnd: (details) {
                                if (details.velocity.pixelsPerSecond.dx > 500) {
                                  _nextProfile();
                                } else if (details.velocity.pixelsPerSecond.dx < -500) {
                                  _nextProfile();
                                }
                              },
                              onVerticalDragEnd: (details) {
                                // Removed super like functionality
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                child: Card(
                                  elevation: 8,
                                  shadowColor: Colors.black.withValues(alpha: 0.1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: Stack(
                                    children: [
                                      Column(
                                        children: [
                                          Expanded(
                                            flex: 3,
                                            child: Container(
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  begin: Alignment.topLeft,
                                                  end: Alignment.bottomRight,
                                                  colors: [
                                                    AppTheme.cadillac.withValues(alpha: 0.8),
                                                    AppTheme.goldenGrass.withValues(alpha: 0.9),
                                                  ],
                                                ),
                                              ),
                                              child: Stack(
                                                children: [
                                                  Positioned.fill(
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        gradient: RadialGradient(
                                                          center: Alignment.topRight,
                                                          radius: 1.5,
                                                          colors: [
                                                            Colors.white.withValues(alpha: 0.1),
                                                            Colors.transparent,
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  Center(
                                                    child: Container(
                                                      padding: const EdgeInsets.all(24),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white.withValues(alpha: 0.2),
                                                        shape: BoxShape.circle,
                                                      ),
                                                      child: const Icon(
                                                        Icons.person,
                                                        size: 80,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                  if (profile.hearingStatus.isNotEmpty)
                                                    Positioned(
                                                      top: 16,
                                                      right: 16,
                                                      child: Container(
                                                        padding: const EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                          vertical: 6,
                                                        ),
                                                        decoration: BoxDecoration(
                                                          color: _getHearingLevelColor(profile.hearingStatus),
                                                          borderRadius: BorderRadius.circular(16),
                                                          boxShadow: const [
                                                            BoxShadow(
                                                              color: Colors.black12,
                                                              blurRadius: 4,
                                                              offset: Offset(0, 2),
                                                            ),
                                                          ],
                                                        ),
                                                        child: Text(
                                                          profile.hearingStatus,
                                                          style: const TextStyle(
                                                            color: Colors.white,
                                                            fontSize: 11,
                                                            fontWeight: FontWeight.w600,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Padding(
                                              padding: const EdgeInsets.all(20),
                                              child: SingleChildScrollView(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: Column(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            children: [
                                                              Text(
                                                                profile.displayName,
                                                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                                                  color: AppTheme.lividBrown,
                                                                  fontWeight: FontWeight.w700,
                                                                  fontSize: 22,
                                                                  letterSpacing: -0.5,
                                                                ),
                                                                overflow: TextOverflow.ellipsis,
                                                                maxLines: 1,
                                                              ),
                                                              if (profile.age > 0)
                                                                Text(
                                                                  '${profile.age} years old',
                                                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                                    color: AppTheme.buccaneer.withValues(alpha: 0.7),
                                                                    fontSize: 13,
                                                                    fontWeight: FontWeight.w500,
                                                                  ),
                                                                ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 12),
                                                    if (profile.occupation.isNotEmpty || profile.location.isNotEmpty)
                                                      Container(
                                                        padding: const EdgeInsets.all(14),
                                                        decoration: BoxDecoration(
                                                          color: const Color(0xFFF8F9FA),
                                                          borderRadius: BorderRadius.circular(12),
                                                          border: Border.all(
                                                            color: AppTheme.cadillac.withValues(alpha: 0.1),
                                                          ),
                                                        ),
                                                        child: Column(
                                                          children: [
                                                            if (profile.occupation.isNotEmpty)
                                                              _buildInfoRow(
                                                                icon: Icons.work_outline,
                                                                text: profile.occupation,
                                                              ),
                                                            if (profile.occupation.isNotEmpty && profile.location.isNotEmpty)
                                                              const SizedBox(height: 6),
                                                            if (profile.location.isNotEmpty)
                                                              _buildInfoRow(
                                                                icon: Icons.location_on_outlined,
                                                                text: profile.location,
                                                              ),
                                                          ],
                                                        ),
                                                      ),
                                                    const SizedBox(height: 12),
                                                    if (profile.bio.isNotEmpty)
                                                      Container(
                                                        width: double.infinity,
                                                        constraints: const BoxConstraints(
                                                          minHeight: 60,
                                                          maxHeight: 120,
                                                        ),
                                                        padding: const EdgeInsets.all(14),
                                                        decoration: BoxDecoration(
                                                          color: AppTheme.cream.withValues(alpha: 0.3),
                                                          borderRadius: BorderRadius.circular(12),
                                                        ),
                                                        child: SingleChildScrollView(
                                                          child: Text(
                                                            profile.bio,
                                                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                              color: AppTheme.lividBrown.withValues(alpha: 0.8),
                                                              fontSize: 13,
                                                              height: 1.4,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    if (profile.interests.isNotEmpty) ...[
                                                      const SizedBox(height: 12),
                                                      Text(
                                                        'Interests',
                                                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                                          color: AppTheme.buccaneer.withValues(alpha: 0.7),
                                                          fontWeight: FontWeight.w600,
                                                          fontSize: 11,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 6),
                                                      Wrap(
                                                        spacing: 6,
                                                        runSpacing: 4,
                                                        children: profile.interests
                                                            .take(4)
                                                            .map((interest) => Container(
                                                                  padding: const EdgeInsets.symmetric(
                                                                    horizontal: 10,
                                                                    vertical: 4,
                                                                  ),
                                                                  decoration: BoxDecoration(
                                                                    color: AppTheme.cadillac.withValues(alpha: 0.1),
                                                                    borderRadius: BorderRadius.circular(14),
                                                                    border: Border.all(
                                                                      color: AppTheme.cadillac.withValues(alpha: 0.2),
                                                                    ),
                                                                  ),
                                                                  child: Text(
                                                                    interest,
                                                                    style: const TextStyle(
                                                                      color: AppTheme.cadillac,
                                                                      fontSize: 10,
                                                                      fontWeight: FontWeight.w600,
                                                                    ),
                                                                  ),
                                                                ))
                                                            .toList(),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (_processingProfiles.isNotEmpty &&
                                          _currentIndex < _profiles.length &&
                                          _processingProfiles.contains(_profiles[_currentIndex].uid))
                                        Positioned.fill(
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.black.withValues(alpha: 0.3),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: const Center(
                                              child: CircularProgressIndicator(
                                                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.cadillac),
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildActionButton(
                      icon: Icons.close,
                      label: 'Pass',
                      color: const Color(0xFF6B7280),
                      onTap: (_isLoading || _profiles.isEmpty || _currentIndex >= _profiles.length)
                          ? null
                          : () {
                              if (_currentIndex < _profiles.length &&
                                  !_processingProfiles.contains(_profiles[_currentIndex].uid)) {
                                _handleSkip(_profiles[_currentIndex]);
                              }
                            },
                    ),
                    _buildActionButton(
                      icon: Icons.favorite,
                      label: 'Like',
                      color: AppTheme.cadillac,
                      isPrimary: true,
                      onTap: (_isLoading || _profiles.isEmpty || _currentIndex >= _profiles.length)
                          ? null
                          : () {
                              if (_currentIndex < _profiles.length &&
                                  !_processingProfiles.contains(_profiles[_currentIndex].uid)) {
                                _handleLike(_profiles[_currentIndex]);
                              }
                            },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String text,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppTheme.buccaneer.withValues(alpha: 0.6),
          size: 16,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: AppTheme.lividBrown.withValues(alpha: 0.8),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    bool isPrimary = false,
    VoidCallback? onTap,
  }) {
    final isDisabled = onTap == null;
    final currentProfile = _profiles.isNotEmpty && _currentIndex < _profiles.length 
        ? _profiles[_currentIndex] 
        : null;
    final isProcessing = currentProfile != null && _processingProfiles.contains(currentProfile.uid);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: isPrimary ? color : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: color.withValues(alpha: isPrimary ? 1.0 : 0.3),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: isPrimary ? 0.3 : 0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(32),
              onTap: isDisabled || isProcessing ? null : onTap,
              child: isProcessing 
                ? Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isPrimary ? Colors.white : color,
                        ),
                      ),
                    ),
                  )
                : Icon(
                    icon,
                    color: isPrimary ? Colors.white : color,
                    size: 24,
                  ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: isDisabled || isProcessing 
              ? AppTheme.buccaneer.withValues(alpha: 0.4)
              : AppTheme.lividBrown.withValues(alpha: 0.8),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Color _getHearingLevelColor(String level) {
    switch (level.toLowerCase()) {
      case 'deaf':
        return Colors.red;
      case 'hard of hearing':
        return Colors.orange;
      case 'hearing':
        return Colors.green;
      case 'cochlear implant user':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}
