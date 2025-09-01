import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/app_theme.dart';
import '../../services/match_service.dart';

class PreferencesScreen extends ConsumerStatefulWidget {
  const PreferencesScreen({super.key});

  @override
  ConsumerState<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends ConsumerState<PreferencesScreen> {
  final _matchService = MatchService();
  
  RangeValues _ageRange = const RangeValues(18, 35);
  double _maxDistance = 50;
  String _preferredGender = 'Any';
  List<String> _preferredHearingStatuses = [];
  bool _isLoading = false;

  final List<String> _genderOptions = ['Any', 'Male', 'Female', 'Other'];
  final List<String> _hearingStatusOptions = [
    'Deaf',
    'Hard of Hearing', 
    'Hearing',
    'Cochlear Implant User'
  ];

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);
    
    try {
      final prefs = await _matchService.getUserPreferences(user.uid);
      if (prefs != null) {
        setState(() {
          _ageRange = RangeValues(
            (prefs['minAge'] ?? 18).toDouble(),
            (prefs['maxAge'] ?? 35).toDouble(),
          );
          _maxDistance = (prefs['maxDistance'] ?? 50).toDouble();
          _preferredGender = prefs['preferredGender'] ?? 'Any';
          _preferredHearingStatuses = List<String>.from(prefs['preferredHearingStatuses'] ?? []);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading preferences: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _savePreferences() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);
    
    try {
      await _matchService.updateUserPreferences(user.uid, {
        'minAge': _ageRange.start.round(),
        'maxAge': _ageRange.end.round(),
        'maxDistance': _maxDistance.round(),
        'preferredGender': _preferredGender == 'Any' ? null : _preferredGender,
        'preferredHearingStatuses': _preferredHearingStatuses,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Preferences saved successfully!'),
            backgroundColor: AppTheme.cadillac,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving preferences: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                      'Discovery Preferences',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.lividBrown,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 48), // Balance the back button
                  ],
                ),
              ),

              // Content
              Expanded(
                child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Age Range
                          _buildSectionCard(
                            title: 'Age Range',
                            child: Column(
                              children: [
                                Text(
                                  '${_ageRange.start.round()} - ${_ageRange.end.round()} years',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppTheme.cadillac,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                RangeSlider(
                                  values: _ageRange,
                                  min: 18,
                                  max: 80,
                                  divisions: 62,
                                  activeColor: AppTheme.cadillac,
                                  inactiveColor: AppTheme.cadillac.withValues(alpha: 0.3),
                                  onChanged: (values) {
                                    setState(() => _ageRange = values);
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Distance
                          _buildSectionCard(
                            title: 'Maximum Distance',
                            child: Column(
                              children: [
                                Text(
                                  '${_maxDistance.round()} km',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppTheme.cadillac,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Slider(
                                  value: _maxDistance,
                                  min: 1,
                                  max: 200,
                                  divisions: 199,
                                  activeColor: AppTheme.cadillac,
                                  inactiveColor: AppTheme.cadillac.withValues(alpha: 0.3),
                                  onChanged: (value) {
                                    setState(() => _maxDistance = value);
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Gender Preference
                          _buildSectionCard(
                            title: 'Gender Preference',
                            child: Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              children: _genderOptions.map((gender) {
                                final isSelected = _preferredGender == gender;
                                return GestureDetector(
                                  onTap: () => setState(() => _preferredGender = gender),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      gradient: isSelected ? AppTheme.primaryGradient : null,
                                      color: isSelected ? null : Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isSelected ? Colors.transparent : AppTheme.cadillac.withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: Text(
                                      gender,
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : AppTheme.lividBrown,
                                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Hearing Status Preference
                          _buildSectionCard(
                            title: 'Hearing Status Preference',
                            subtitle: 'Select all that apply',
                            child: Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              children: _hearingStatusOptions.map((status) {
                                final isSelected = _preferredHearingStatuses.contains(status);
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      if (isSelected) {
                                        _preferredHearingStatuses.remove(status);
                                      } else {
                                        _preferredHearingStatuses.add(status);
                                      }
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      gradient: isSelected ? AppTheme.goldGradient : null,
                                      color: isSelected ? null : Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isSelected ? Colors.transparent : AppTheme.goldenGrass.withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: Text(
                                      status,
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : AppTheme.lividBrown,
                                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
              ),

              // Save Button
              Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _savePreferences,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              'Save Preferences',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppTheme.lividBrown,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.buccaneer.withValues(alpha: 0.7),
              ),
            ),
          ],
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
