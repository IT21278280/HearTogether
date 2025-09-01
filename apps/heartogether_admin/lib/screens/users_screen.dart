import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/admin_theme.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  String _searchQuery = '';
  String _statusFilter = 'All';
  String _verificationFilter = 'All';
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _users = [
    {
      'id': '1',
      'displayName': 'John Doe',
      'email': 'john.doe@example.com',
      'age': 28,
      'location': 'Colombo, Sri Lanka',
      'hearingLevel': 'Moderate',
      'verified': true,
      'status': 'Active',
      'joinDate': DateTime.now().subtract(const Duration(days: 30)),
      'lastActive': DateTime.now().subtract(const Duration(hours: 2)),
      'profilePicture': 'https://example.com/profile1.jpg',
      'phone': '+94 77 123 4567',
      'bio': 'Looking for meaningful connections in the hearing-impaired community.',
      'interests': ['Music', 'Reading', 'Travel'],
      'matchCount': 15,
      'reportCount': 0,
    },
    {
      'id': '2',
      'displayName': 'Jane Smith',
      'email': 'jane.smith@example.com',
      'age': 25,
      'location': 'Kandy, Sri Lanka',
      'hearingLevel': 'Mild',
      'verified': false,
      'status': 'Active',
      'joinDate': DateTime.now().subtract(const Duration(days: 15)),
      'lastActive': DateTime.now().subtract(const Duration(hours: 5)),
      'profilePicture': 'https://example.com/profile2.jpg',
      'phone': '+94 77 234 5678',
      'bio': 'Passionate about art and connecting with like-minded people.',
      'interests': ['Art', 'Photography', 'Cooking'],
      'matchCount': 8,
      'reportCount': 0,
    },
    {
      'id': '3',
      'displayName': 'Mike Johnson',
      'email': 'mike.johnson@example.com',
      'age': 32,
      'location': 'Galle, Sri Lanka',
      'hearingLevel': 'Severe',
      'verified': true,
      'status': 'Inactive',
      'joinDate': DateTime.now().subtract(const Duration(days: 60)),
      'lastActive': DateTime.now().subtract(const Duration(days: 7)),
      'profilePicture': 'https://example.com/profile3.jpg',
      'phone': '+94 77 345 6789',
      'bio': 'Tech enthusiast seeking genuine relationships.',
      'interests': ['Technology', 'Gaming', 'Movies'],
      'matchCount': 22,
      'reportCount': 1,
    },
    {
      'id': '4',
      'displayName': 'Sarah Wilson',
      'email': 'sarah.wilson@example.com',
      'age': 29,
      'location': 'Jaffna, Sri Lanka',
      'hearingLevel': 'Moderate',
      'verified': false,
      'status': 'Suspended',
      'joinDate': DateTime.now().subtract(const Duration(days: 45)),
      'lastActive': DateTime.now().subtract(const Duration(days: 3)),
      'profilePicture': 'https://example.com/profile4.jpg',
      'phone': '+94 77 456 7890',
      'bio': 'Love nature and outdoor activities.',
      'interests': ['Hiking', 'Nature', 'Yoga'],
      'matchCount': 12,
      'reportCount': 3,
    },
    {
      'id': '5',
      'displayName': 'David Brown',
      'email': 'david.brown@example.com',
      'age': 31,
      'location': 'Negombo, Sri Lanka',
      'hearingLevel': 'Mild',
      'verified': true,
      'status': 'Active',
      'joinDate': DateTime.now().subtract(const Duration(days: 90)),
      'lastActive': DateTime.now().subtract(const Duration(minutes: 30)),
      'profilePicture': 'https://example.com/profile5.jpg',
      'phone': '+94 77 567 8901',
      'bio': 'Sports lover and fitness enthusiast.',
      'interests': ['Sports', 'Fitness', 'Music'],
      'matchCount': 28,
      'reportCount': 0,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users Management'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Dashboard',
          onPressed: () => context.go('/dashboard'),
        ),
        actions: [
          Tooltip(
            message: 'Create new user account',
            child: ElevatedButton.icon(
              onPressed: _showCreateUserDialog,
              icon: const Icon(Icons.add),
              label: const Text('New User'),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AdminTheme.backgroundGradient,
        ),
        child: Padding(
          padding: EdgeInsets.all(AdminTheme.getResponsivePadding(context)),
          child: Column(
            children: [
              _buildStatsCards(),
              const SizedBox(height: 24),
              _buildSearchAndFilters(),
              const SizedBox(height: 16),
              _buildUsersTable(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsCards() {
    final totalUsers = _users.length;
    final activeUsers = _users.where((u) => u['status'] == 'Active').length;
    final verifiedUsers = _users.where((u) => u['verified'] == true).length;
    final suspendedUsers = _users.where((u) => u['status'] == 'Suspended').length;

    return Row(
      children: [
        Expanded(child: _buildStatCard('Total Users', totalUsers.toString(), Icons.people, AdminTheme.primaryGradient)),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Active', activeUsers.toString(), Icons.person, const LinearGradient(colors: [Colors.green, Colors.teal]))),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Verified', verifiedUsers.toString(), Icons.verified, const LinearGradient(colors: [Colors.blue, Colors.indigo]))),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Suspended', suspendedUsers.toString(), Icons.block, const LinearGradient(colors: [Colors.red, Colors.deepOrange]))),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, LinearGradient gradient) {
    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const Spacer(),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AdminTheme.lividBrown,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: AdminTheme.buccaneer.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Search users by name, email, or location...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase();
                  });
                },
              ),
            ),
            const SizedBox(width: 16),
            DropdownButton<String>(
              value: _statusFilter,
              items: const [
                DropdownMenuItem(value: 'All', child: Text('All Status')),
                DropdownMenuItem(value: 'Active', child: Text('Active')),
                DropdownMenuItem(value: 'Inactive', child: Text('Inactive')),
                DropdownMenuItem(value: 'Suspended', child: Text('Suspended')),
              ],
              onChanged: (value) {
                setState(() {
                  _statusFilter = value ?? 'All';
                });
              },
            ),
            const SizedBox(width: 16),
            DropdownButton<String>(
              value: _verificationFilter,
              items: const [
                DropdownMenuItem(value: 'All', child: Text('All Verification')),
                DropdownMenuItem(value: 'Verified', child: Text('Verified')),
                DropdownMenuItem(value: 'Unverified', child: Text('Unverified')),
              ],
              onChanged: (value) {
                setState(() {
                  _verificationFilter = value ?? 'All';
                });
              },
            ),
            const SizedBox(width: 16),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _searchQuery = '';
                  _statusFilter = 'All';
                  _verificationFilter = 'All';
                  _searchController.clear();
                });
              },
              icon: const Icon(Icons.clear),
              label: const Text('Clear'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersTable() {
    final filteredUsers = _users.where((user) {
      final matchesSearch = _searchQuery.isEmpty ||
          user['displayName'].toString().toLowerCase().contains(_searchQuery) ||
          user['email'].toString().toLowerCase().contains(_searchQuery) ||
          user['location'].toString().toLowerCase().contains(_searchQuery);
      
      final matchesStatus = _statusFilter == 'All' || user['status'] == _statusFilter;
      final matchesVerification = _verificationFilter == 'All' || 
          (_verificationFilter == 'Verified' && user['verified'] == true) ||
          (_verificationFilter == 'Unverified' && user['verified'] == false);
      
      return matchesSearch && matchesStatus && matchesVerification;
    }).toList();

    return Expanded(
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text(
                    'Users (${filteredUsers.length})',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  Text(
                    'Showing ${filteredUsers.length} of ${_users.length} users',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: MediaQuery.of(context).size.width - 64,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(AdminTheme.champagne.withValues(alpha: 0.3)),
                    border: TableBorder.all(color: AdminTheme.champagne, width: 1),
                    columns: const [
                      DataColumn(label: Text('User')),
                      DataColumn(label: Text('Email')),
                      DataColumn(label: Text('Age')),
                      DataColumn(label: Text('Location')),
                      DataColumn(label: Text('Hearing Level')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Matches')),
                      DataColumn(label: Text('Last Active')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: filteredUsers.map((user) => DataRow(
                      cells: [
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: AdminTheme.cadillac,
                                child: Text(
                                  user['displayName'].toString().substring(0, 1).toUpperCase(),
                                  style: const TextStyle(color: Colors.white, fontSize: 12),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    user['displayName'],
                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  if (user['verified'] == true)
                                    const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.verified, size: 12, color: Colors.blue),
                                        SizedBox(width: 2),
                                        Text('Verified', style: TextStyle(fontSize: 10, color: Colors.blue)),
                                      ],
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        DataCell(Text(user['email'])),
                        DataCell(Text(user['age'].toString())),
                        DataCell(
                          SizedBox(
                            width: 120,
                            child: Text(
                              user['location'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getHearingLevelColor(user['hearingLevel']).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: _getHearingLevelColor(user['hearingLevel'])),
                            ),
                            child: Text(
                              user['hearingLevel'],
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getStatusColor(user['status']).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _getStatusColor(user['status'])),
                            ),
                            child: Text(
                              user['status'],
                              style: TextStyle(
                                color: _getStatusColor(user['status']),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.favorite, size: 14, color: Colors.red),
                              const SizedBox(width: 4),
                              Text(user['matchCount'].toString()),
                            ],
                          ),
                        ),
                        DataCell(Text(_formatDate(user['lastActive']))),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.visibility, size: 18),
                                onPressed: () => _showViewUserDialog(user),
                                tooltip: 'View User',
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit, size: 18),
                                onPressed: () => _showEditUserDialog(user),
                                tooltip: 'Edit User',
                              ),
                              IconButton(
                                icon: Icon(
                                  user['status'] == 'Suspended' ? Icons.restore : Icons.block,
                                  size: 18,
                                  color: user['status'] == 'Suspended' ? Colors.green : Colors.orange,
                                ),
                                onPressed: () => _toggleUserStatus(user),
                                tooltip: user['status'] == 'Suspended' ? 'Restore User' : 'Suspend User',
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                                onPressed: () => _showDeleteConfirmation(user),
                                tooltip: 'Delete User',
                              ),
                            ],
                          ),
                        ),
                      ],
                    )).toList(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getHearingLevelColor(String level) {
    switch (level) {
      case 'Mild': return Colors.green;
      case 'Moderate': return Colors.orange;
      case 'Severe': return Colors.red;
      default: return Colors.grey;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Active': return Colors.green;
      case 'Inactive': return Colors.grey;
      case 'Suspended': return Colors.red;
      default: return Colors.grey;
    }
  }

  void _toggleUserStatus(Map<String, dynamic> user) {
    setState(() {
      if (user['status'] == 'Suspended') {
        user['status'] = 'Active';
      } else {
        user['status'] = 'Suspended';
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('User ${user['displayName']} status updated to ${user['status']}')),
    );
  }

  void _showCreateUserDialog() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final bioController = TextEditingController();
    String hearingLevel = 'Moderate';
    String location = 'Colombo, Sri Lanka';
    int age = 25;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New User'),
        content: SizedBox(
          width: 500,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) => value?.isEmpty ?? true ? 'Name is required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email),
                    ),
                    validator: (value) {
                      if (value?.isEmpty ?? true) return 'Email is required';
                      if (!value!.contains('@')) return 'Invalid email format';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone),
                    ),
                    validator: (value) => value?.isEmpty ?? true ? 'Phone is required' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: age.toString(),
                          decoration: const InputDecoration(
                            labelText: 'Age',
                            prefixIcon: Icon(Icons.cake),
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (value) => age = int.tryParse(value) ?? 25,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: hearingLevel,
                          decoration: const InputDecoration(
                            labelText: 'Hearing Level',
                            prefixIcon: Icon(Icons.hearing),
                          ),
                          items: ['Mild', 'Moderate', 'Severe'].map((level) =>
                            DropdownMenuItem(value: level, child: Text(level))
                          ).toList(),
                          onChanged: (value) => hearingLevel = value!,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: bioController,
                    decoration: const InputDecoration(
                      labelText: 'Bio',
                      prefixIcon: Icon(Icons.description),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final newUser = {
                  'id': (_users.length + 1).toString(),
                  'displayName': nameController.text,
                  'email': emailController.text,
                  'phone': phoneController.text,
                  'age': age,
                  'location': location,
                  'hearingLevel': hearingLevel,
                  'bio': bioController.text,
                  'verified': false,
                  'status': 'Active',
                  'joinDate': DateTime.now(),
                  'lastActive': DateTime.now(),
                  'profilePicture': 'https://example.com/default.jpg',
                  'interests': <String>[],
                  'matchCount': 0,
                  'reportCount': 0,
                };
                setState(() {
                  _users.add(newUser);
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('User "${nameController.text}" created successfully'),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text('Create User'),
          ),
        ],
      ),
    );
  }

  void _showEditUserDialog(Map<String, dynamic> user) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: user['displayName']);
    final emailController = TextEditingController(text: user['email']);
    final phoneController = TextEditingController(text: user['phone']);
    final bioController = TextEditingController(text: user['bio']);
    String hearingLevel = user['hearingLevel'];
    int age = user['age'];
    bool verified = user['verified'];
    String status = user['status'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit User: ${user['displayName']}'),
        content: SizedBox(
          width: 500,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) => value?.isEmpty ?? true ? 'Name is required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email),
                    ),
                    validator: (value) {
                      if (value?.isEmpty ?? true) return 'Email is required';
                      if (!value!.contains('@')) return 'Invalid email format';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone),
                    ),
                    validator: (value) => value?.isEmpty ?? true ? 'Phone is required' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: age.toString(),
                          decoration: const InputDecoration(
                            labelText: 'Age',
                            prefixIcon: Icon(Icons.cake),
                          ),
                          keyboardType: TextInputType.number,
                          onChanged: (value) => age = int.tryParse(value) ?? age,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: hearingLevel,
                          decoration: const InputDecoration(
                            labelText: 'Hearing Level',
                            prefixIcon: Icon(Icons.hearing),
                          ),
                          items: ['Mild', 'Moderate', 'Severe'].map((level) =>
                            DropdownMenuItem(value: level, child: Text(level))
                          ).toList(),
                          onChanged: (value) => hearingLevel = value!,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: status,
                          decoration: const InputDecoration(
                            labelText: 'Status',
                            prefixIcon: Icon(Icons.circle),
                          ),
                          items: ['Active', 'Suspended', 'Inactive'].map((s) =>
                            DropdownMenuItem(value: s, child: Text(s))
                          ).toList(),
                          onChanged: (value) => status = value!,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CheckboxListTile(
                          title: const Text('Verified'),
                          value: verified,
                          onChanged: (value) => setState(() => verified = value!),
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: bioController,
                    decoration: const InputDecoration(
                      labelText: 'Bio',
                      prefixIcon: Icon(Icons.description),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                setState(() {
                  user['displayName'] = nameController.text;
                  user['email'] = emailController.text;
                  user['phone'] = phoneController.text;
                  user['age'] = age;
                  user['hearingLevel'] = hearingLevel;
                  user['bio'] = bioController.text;
                  user['verified'] = verified;
                  user['status'] = status;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('User "${nameController.text}" updated successfully'),
                    backgroundColor: Colors.blue,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text('Update User'),
          ),
        ],
      ),
    );
  }

  void _showViewUserDialog(Map<String, dynamic> user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: NetworkImage(user['profilePicture']),
              onBackgroundImageError: (_, __) {},
              child: user['profilePicture'] == null ? const Icon(Icons.person) : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user['displayName'], style: const TextStyle(fontSize: 20)),
                  Text(user['email'], style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                ],
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Phone', user['phone'], Icons.phone),
                _buildInfoRow('Age', '${user['age']} years', Icons.cake),
                _buildInfoRow('Location', user['location'], Icons.location_on),
                _buildInfoRow('Hearing Level', user['hearingLevel'], Icons.hearing),
                _buildInfoRow('Status', user['status'], Icons.circle, 
                  color: user['status'] == 'Active' ? Colors.green : Colors.red),
                _buildInfoRow('Verified', user['verified'] ? 'Yes' : 'No', Icons.verified,
                  color: user['verified'] ? Colors.green : Colors.orange),
                _buildInfoRow('Join Date', _formatDate(user['joinDate']), Icons.calendar_today),
                _buildInfoRow('Last Active', _formatDate(user['lastActive']), Icons.access_time),
                _buildInfoRow('Matches', '${user['matchCount']}', Icons.favorite),
                _buildInfoRow('Reports', '${user['reportCount']}', Icons.report,
                  color: user['reportCount'] > 0 ? Colors.red : Colors.green),
                const SizedBox(height: 16),
                const Text('Bio:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(user['bio'] ?? 'No bio available'),
                const SizedBox(height: 16),
                const Text('Interests:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: (user['interests'] as List<String>).map((interest) =>
                    Chip(label: Text(interest))
                  ).toList(),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showEditUserDialog(user);
            },
            child: const Text('Edit User'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color ?? Colors.grey[600]),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
          Expanded(child: Text(value, style: TextStyle(color: color))),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _showDeleteConfirmation(Map<String, dynamic> user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to delete user "${user['displayName']}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _users.removeWhere((u) => u['id'] == user['id']);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('User "${user['displayName']}" deleted successfully'),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
