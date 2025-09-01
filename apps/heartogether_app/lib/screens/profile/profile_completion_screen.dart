import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../../services/user_service.dart';
import '../../theme/app_theme.dart';

class ProfileCompletionScreen extends ConsumerStatefulWidget {
  const ProfileCompletionScreen({super.key});

  @override
  ConsumerState<ProfileCompletionScreen> createState() => _ProfileCompletionScreenState();
}

class _ProfileCompletionScreenState extends ConsumerState<ProfileCompletionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  final _ageController = TextEditingController();
  final _locationController = TextEditingController();
  final _bioController = TextEditingController();
  final _occupationController = TextEditingController();
  final _interestsController = TextEditingController();
  
  String _selectedGender = '';
  String _selectedHearingStatus = '';
  bool _isLoading = false;
  
  final userService = UserService();

  @override
  void dispose() {
    _displayNameController.dispose();
    _ageController.dispose();
    _locationController.dispose();
    _bioController.dispose();
    _occupationController.dispose();
    _interestsController.dispose();
    super.dispose();
  }

  Future<void> _completeProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('User not authenticated');
      
      final profileData = {
        'displayName': _displayNameController.text.trim(),
        'age': int.tryParse(_ageController.text) ?? 0,
        'location': _locationController.text.trim(),
        'bio': _bioController.text.trim(),
        'occupation': _occupationController.text.trim(),
        'interests': _interestsController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
        'gender': _selectedGender,
        'hearingStatus': _selectedHearingStatus,
        'isProfileComplete': true,
        'updatedAt': DateTime.now().toIso8601String(),
      };
      
      await userService.updateUserProfile(user.uid, profileData);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile completed successfully!'),
            backgroundColor: AppTheme.cadillac,
          ),
        );
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error completing profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  
                  // Header
                  Text(
                    'Complete Your Profile',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: AppTheme.lividBrown,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Help others get to know you better by completing your profile',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.buccaneer.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Display Name
                  _buildTextField(
                    controller: _displayNameController,
                    label: 'Display Name',
                    icon: Icons.person,
                    validator: (value) {
                      if (value?.isEmpty ?? true) return 'Display name is required';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  
                  // Age
                  _buildTextField(
                    controller: _ageController,
                    label: 'Age',
                    icon: Icons.cake,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value?.isEmpty ?? true) return 'Age is required';
                      final age = int.tryParse(value!);
                      if (age == null || age < 18 || age > 100) {
                        return 'Please enter a valid age (18-100)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  
                  // Gender Selection
                  _buildDropdownField(
                    value: _selectedGender,
                    label: 'Gender',
                    icon: Icons.wc,
                    items: ['Male', 'Female', 'Other', 'Prefer not to say'],
                    onChanged: (value) => setState(() => _selectedGender = value ?? ''),
                    validator: (value) {
                      if (value?.isEmpty ?? true) return 'Please select your gender';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  
                  // Location
                  _buildTextField(
                    controller: _locationController,
                    label: 'Location',
                    icon: Icons.location_on,
                    validator: (value) {
                      if (value?.isEmpty ?? true) return 'Location is required';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  
                  // Hearing Status
                  _buildDropdownField(
                    value: _selectedHearingStatus,
                    label: 'Hearing Status',
                    icon: Icons.hearing,
                    items: ['Deaf', 'Hard of Hearing', 'Hearing', 'Cochlear Implant User'],
                    onChanged: (value) => setState(() => _selectedHearingStatus = value ?? ''),
                    validator: (value) {
                      if (value?.isEmpty ?? true) return 'Please select your hearing status';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  
                  // Occupation
                  _buildTextField(
                    controller: _occupationController,
                    label: 'Occupation',
                    icon: Icons.work,
                  ),
                  const SizedBox(height: 20),
                  
                  // Interests
                  _buildTextField(
                    controller: _interestsController,
                    label: 'Interests (comma separated)',
                    icon: Icons.favorite,
                    maxLines: 2,
                    hintText: 'e.g., Reading, Travel, Photography',
                  ),
                  const SizedBox(height: 20),
                  
                  // Bio
                  _buildTextField(
                    controller: _bioController,
                    label: 'Bio',
                    icon: Icons.description,
                    maxLines: 4,
                    hintText: 'Tell others about yourself...',
                  ),
                  const SizedBox(height: 32),
                  
                  // Complete Profile Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _completeProfile,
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
                                'Complete Profile',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Skip Button
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => context.go('/'),
                      child: Text(
                        'Skip for now',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.buccaneer,
                        ),
                      ),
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
  
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hintText,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lividBrown.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          hintText: hintText,
          prefixIcon: Icon(icon, color: AppTheme.cadillac),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppTheme.cadillac, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
        ),
      ),
    );
  }
  
  Widget _buildDropdownField({
    required String value,
    required String label,
    required IconData icon,
    required List<String> items,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lividBrown.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: value.isEmpty ? null : value,
        onChanged: onChanged,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppTheme.cadillac),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppTheme.cadillac, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
        ),
        items: items.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item),
          );
        }).toList(),
      ),
    );
  }
}
