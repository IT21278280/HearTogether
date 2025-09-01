import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/app_theme.dart';
import '../../services/user_service.dart';
import '../../services/logger_service.dart';
import '../../models/user_profile.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  final UserProfile? userProfile;
  
  const EditProfileScreen({super.key, this.userProfile});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _locationController = TextEditingController();
  final _ageController = TextEditingController();
  
  final UserService _userService = UserService();
  
  String _selectedHearingLevel = 'Prefer not to say';
  List<String> _interests = [];
  bool _isLoading = false;
  
  final List<String> _hearingStatusOptions = [
    'Deaf', 'Hard of hearing', 'Hearing', 'Cochlear implant user', 'Prefer not to say'
  ];
  
  final List<String> _availableInterests = [
    'Music', 'Movies', 'Travel', 'Reading', 'Sports', 'Cooking', 
    'Photography', 'Art', 'Technology', 'Dancing', 'Gaming', 'Fitness'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.userProfile != null) {
      _displayNameController.text = widget.userProfile!.displayName;
      _bioController.text = widget.userProfile!.bio;
      _locationController.text = widget.userProfile!.location;
      _ageController.text = widget.userProfile!.age.toString();
      
      _selectedHearingLevel = widget.userProfile!.hearingStatus.isNotEmpty 
          ? widget.userProfile!.hearingStatus 
          : 'Prefer not to say';
      _interests = List.from(widget.userProfile!.interests);
    }
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      LoggerService.info('Opening image picker dialog', 'EditProfile');
      
      // Show image source selection dialog
      final source = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Select Image Source'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () => Navigator.pop(context, 'gallery'),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () => Navigator.pop(context, 'camera'),
              ),
            ],
          ),
        ),
      );

      if (source != null && mounted) {
        LoggerService.info('User selected $source for image upload', 'EditProfile');
        
        // Simulate image upload process
        setState(() => _isLoading = true);
        
        // Simulate Firebase Storage upload
        LoggerService.info('Simulating Firebase Storage upload...', 'EditProfile');
        await Future.delayed(const Duration(seconds: 2));
        
        if (mounted) {
          setState(() => _isLoading = false);
          LoggerService.success('Profile photo upload simulation completed', 'EditProfile');
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${source == "camera" ? "Camera" : "Gallery"} photo uploaded successfully!'),
              backgroundColor: AppTheme.cadillac,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      LoggerService.error('Failed to pick/upload image', e, 'EditProfile');
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('No authenticated user');
      
      // Create update data map
      final updateData = {
        'displayName': _displayNameController.text.trim(),
        'bio': _bioController.text.trim(),
        'age': int.parse(_ageController.text.trim()),
        'location': _locationController.text.trim(),
        'hearingStatus': _selectedHearingLevel,
        'interests': _interests,
        'isProfileComplete': true,
      };
      
      // Update profile in Firestore
      await _userService.updateUserProfile(user.uid, updateData);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: const Text(
          'Edit Profile',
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
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveProfile,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Save',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              // Profile Photo Section
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.cadillac,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.buccaneer.withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: widget.userProfile?.photoURL.isNotEmpty == true
                            ? Image.network(
                                widget.userProfile!.photoURL,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: AppTheme.champagne,
                                    child: const Icon(
                                      Icons.person,
                                      size: 60,
                                      color: AppTheme.lividBrown,
                                    ),
                                  );
                                },
                              )
                            : Container(
                                color: AppTheme.champagne,
                                child: const Icon(
                                  Icons.person,
                                  size: 60,
                                  color: AppTheme.lividBrown,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.camera_alt, color: AppTheme.cadillac),
                      label: const Text(
                        'Change Photo',
                        style: TextStyle(color: AppTheme.cadillac),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Form Fields
              _buildTextField(
                controller: _displayNameController,
                label: 'Display Name',
                icon: Icons.person_outline,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your display name';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 20),
              
              _buildTextField(
                controller: _bioController,
                label: 'Bio',
                icon: Icons.description_outlined,
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a bio';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 20),
              
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _ageController,
                      label: 'Age',
                      icon: Icons.cake_outlined,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your age';
                        }
                        final age = int.tryParse(value.trim());
                        if (age == null || age < 18 || age > 100) {
                          return 'Please enter a valid age (18-100)';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildTextField(
                      controller: _locationController,
                      label: 'Location',
                      icon: Icons.location_on_outlined,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your location';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // Hearing Level Dropdown
              _buildDropdown(
                label: 'Hearing Level',
                value: _selectedHearingLevel,
                items: _hearingStatusOptions,
                onChanged: (value) {
                  setState(() {
                    _selectedHearingLevel = value!;
                  });
                },
                icon: Icons.hearing_outlined,
              ),
              
              const SizedBox(height: 30),
              
              // Interests Section
              const Text(
                'Interests',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.lividBrown,
                ),
              ),
              const SizedBox(height: 15),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _availableInterests.map((interest) {
                  final isSelected = _interests.contains(interest);
                  return FilterChip(
                    label: Text(interest),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _interests.add(interest);
                        } else {
                          _interests.remove(interest);
                        }
                      });
                    },
                    selectedColor: AppTheme.cadillac,
                    checkmarkColor: AppTheme.lividBrown,
                    backgroundColor: AppTheme.cream,
                    side: BorderSide(
                      color: isSelected ? AppTheme.cadillac : AppTheme.buccaneer,
                    ),
                  );
                }).toList(),
              ),
              
              const SizedBox(height: 40),
            ],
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
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.cadillac),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.buccaneer),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.cadillac, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.buccaneer),
        ),
        filled: true,
        fillColor: Colors.white,
        labelStyle: const TextStyle(color: AppTheme.buccaneer),
      ),
    );
  }
  
  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.buccaneer),
        color: Colors.white,
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppTheme.cadillac),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          labelStyle: const TextStyle(color: AppTheme.buccaneer),
        ),
        items: items.map((String item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item),
          );
        }).toList(),
        onChanged: onChanged,
        dropdownColor: Colors.white,
      ),
    );
  }
}
