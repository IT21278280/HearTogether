import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../services/match_service.dart';
import '../../models/user_profile.dart';

class LikedProfilesScreen extends ConsumerWidget {
  const LikedProfilesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchService = MatchService();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back, color: AppTheme.lividBrown),
                    ),
                    const Spacer(),
                    Text(
                      'Liked Profiles',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.lividBrown,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: StreamBuilder<List<UserProfile>>(
                  stream: matchService.getLikedProfiles(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.favorite_border,
                              size: 64,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Error loading liked profiles',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AppTheme.buccaneer,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final likedProfiles = snapshot.data ?? [];

                    if (likedProfiles.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: const BoxDecoration(
                                gradient: AppTheme.goldGradient,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.favorite_outline,
                                size: 64,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'No Liked Profiles Yet',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppTheme.lividBrown,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Start discovering people to see your liked profiles here',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: AppTheme.buccaneer.withValues(alpha: 0.8),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: likedProfiles.length,
                      itemBuilder: (context, index) {
                        final profile = likedProfiles[index];
                        return _buildProfileCard(context, profile);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, UserProfile profile) {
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
          onTap: () {
            // Navigate to profile detail screen using GoRouter
            context.push('/profile-detail', extra: profile);
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Profile Image
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppTheme.primaryGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.cadillac.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 38,
                      backgroundColor: Colors.transparent,
                      backgroundImage: profile.photoURL.isNotEmpty 
                        ? NetworkImage(profile.photoURL) 
                        : null,
                      child: profile.photoURL.isEmpty 
                        ? const Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.grey,
                          )
                        : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Profile Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                profile.displayName,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: AppTheme.lividBrown,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (profile.age > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.cadillac.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${profile.age}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppTheme.cadillac,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        
                        if (profile.occupation.isNotEmpty || profile.location.isNotEmpty)
                          Row(
                            children: [
                              if (profile.occupation.isNotEmpty) ...[
                                Icon(
                                  Icons.work_outline,
                                  size: 14,
                                  color: AppTheme.buccaneer.withValues(alpha: 0.7),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    profile.occupation,
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.buccaneer.withValues(alpha: 0.8),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                              if (profile.occupation.isNotEmpty && profile.location.isNotEmpty)
                                Text(
                                  ' • ',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppTheme.buccaneer.withValues(alpha: 0.5),
                                  ),
                                ),
                              if (profile.location.isNotEmpty)
                                Text(
                                  profile.location,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppTheme.buccaneer.withValues(alpha: 0.8),
                                  ),
                                ),
                            ],
                          ),
                        const SizedBox(height: 8),
                        
                        // Hearing Status
                        if (profile.hearingStatus.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getHearingStatusColor(profile.hearingStatus),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              profile.hearingStatus,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  // Like indicator
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite,
                      color: Colors.white,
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

  Color _getHearingStatusColor(String status) {
    switch (status.toLowerCase()) {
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
