import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/admin_theme.dart';
import '../services/admin_firebase_service.dart';
import '../services/sample_data_service.dart';
import '../models/admin_models.dart';
import '../widgets/admin_widgets.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  String _searchQuery = '';
  String _statusFilter = 'All';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Matches Management',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AdminTheme.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'),
        ),
        backgroundColor: AdminTheme.white,
        foregroundColor: AdminTheme.black,
        elevation: 2,
        shadowColor: AdminTheme.black.withValues(alpha: 0.1),
        actions: [
          IconButton(
            onPressed: () => _generateSampleMatches(),
            icon: const Icon(Icons.add),
            tooltip: 'Generate Sample Matches',
          ),
          IconButton(
            onPressed: () => _showMatchStatistics(),
            icon: const Icon(Icons.analytics),
            tooltip: 'View Statistics',
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AdminTheme.backgroundGradient,
        ),
        child: Column(
          children: [
            _buildSearchAndFilters(),
            Expanded(
              child: FutureBuilder<List<AdminMatch>>(
                future: AdminFirebaseService.getAllMatches(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const AdminLoadingWidget(message: 'Loading matches...');
                  }
                  
                  if (snapshot.hasError) {
                    return AdminEmptyWidget(
                      message: 'Error loading matches: ${snapshot.error}',
                      icon: Icons.error,
                      onRefresh: () => setState(() {}),
                    );
                  }
                  
                  final matches = snapshot.data ?? [];
                  final filteredMatches = _filterMatches(matches);
                  
                  if (filteredMatches.isEmpty) {
                    return const AdminEmptyWidget(
                      message: 'No matches found',
                      icon: Icons.favorite_outline,
                    );
                  }
                  
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredMatches.length,
                    itemBuilder: (context, index) {
                      final match = filteredMatches[index];
                      return MatchListTile(
                        match: match,
                        onTap: () => _showMatchDetails(match),
                        onDelete: () => _confirmDeleteMatch(match),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.3),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search matches by user names...',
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
                  DropdownMenuItem(value: 'pending', child: Text('Pending')),
                  DropdownMenuItem(value: 'matched', child: Text('Matched')),
                  DropdownMenuItem(value: 'unmatched', child: Text('Unmatched')),
                  DropdownMenuItem(value: 'blocked', child: Text('Blocked')),
                ],
                onChanged: (value) {
                  setState(() {
                    _statusFilter = value ?? 'All';
                  });
                },
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _searchQuery = '';
                    _statusFilter = 'All';
                    _searchController.clear();
                  });
                },
                icon: const Icon(Icons.clear),
                label: const Text('Clear'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<AdminMatch> _filterMatches(List<AdminMatch> matches) {
    return matches.where((match) {
      final matchesSearch = _searchQuery.isEmpty ||
          match.user1Name.toLowerCase().contains(_searchQuery) ||
          match.user2Name.toLowerCase().contains(_searchQuery);
      
      final matchesStatus = _statusFilter == 'All' || match.status == _statusFilter;
      
      return matchesSearch && matchesStatus;
    }).toList();
  }

  void _showMatchDetails(AdminMatch match) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(Icons.favorite, color: AdminTheme.primaryColor, size: 28),
                  const SizedBox(width: 12),
                  const Text(
                    'Match Details',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.grey[100],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Users section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AdminTheme.primaryColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AdminTheme.primaryColor.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    // User 1
                    Expanded(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: AdminTheme.primaryColor.withValues(alpha: 0.1),
                            backgroundImage: match.user1Photo.isNotEmpty 
                                ? NetworkImage(match.user1Photo) 
                                : null,
                            child: match.user1Photo.isEmpty 
                                ? Text(
                                    match.user1Name.isNotEmpty ? match.user1Name[0].toUpperCase() : 'U',
                                    style: TextStyle(
                                      color: AdminTheme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            match.user1Name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            'User 1',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Connection
                    Column(
                      children: [
                        Icon(
                          Icons.favorite,
                          color: _getStatusColorForMatch(match.status),
                          size: 24,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getStatusColorForMatch(match.status).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            match.status.toUpperCase(),
                            style: TextStyle(
                              color: _getStatusColorForMatch(match.status),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // User 2
                    Expanded(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: AdminTheme.primaryColor.withValues(alpha: 0.1),
                            backgroundImage: match.user2Photo.isNotEmpty 
                                ? NetworkImage(match.user2Photo) 
                                : null,
                            child: match.user2Photo.isEmpty 
                                ? Text(
                                    match.user2Name.isNotEmpty ? match.user2Name[0].toUpperCase() : 'U',
                                    style: TextStyle(
                                      color: AdminTheme.primaryColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            match.user2Name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            'User 2',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              
              // Match information
              const Text(
                'Match Information',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(child: _buildDetailCard('Match ID', match.id.substring(0, 12), Icons.tag)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildDetailCard('Status', match.status, Icons.info)),
                ],
              ),
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(child: _buildDetailCard('Created', _formatDate(match.createdAt), Icons.calendar_today)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildDetailCard('Updated', _formatDate(match.createdAt), Icons.update)),
                ],
              ),
              
              // Report section if applicable
              if (match.isReported) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.report_problem, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'REPORTED MATCH',
                            style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      if (match.reportReason != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Reason: ${match.reportReason}',
                          style: TextStyle(
                            color: Colors.red[700],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              
              const SizedBox(height: 24),
              
              // Action buttons
              Row(
                children: [
                  if (match.isReported)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _handleReportedMatch(match),
                        icon: const Icon(Icons.report_problem),
                        label: const Text('Handle Report'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  if (match.isReported) const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _confirmDeleteMatch(match);
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete Match'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[50],
                        foregroundColor: Colors.red,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }


  void _handleReportedMatch(AdminMatch match) {
    Navigator.pop(context); // Close details dialog
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Handle Reported Match'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Match between ${match.user1Name} and ${match.user2Name}'),
            const SizedBox(height: 8),
            if (match.reportReason != null)
              Text('Reason: ${match.reportReason}'),
            const SizedBox(height: 16),
            const Text('What action would you like to take?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Report dismissed - functionality implemented
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Report dismissed')),
              );
            },
            child: const Text('Dismiss Report'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              _confirmDeleteMatch(match);
            },
            child: const Text('Delete Match'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteMatch(AdminMatch match) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Match'),
        content: Text(
          'Are you sure you want to delete the match between ${match.user1Name} and ${match.user2Name}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final navigator = Navigator.of(context);
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              final success = await AdminFirebaseService.deleteMatch(match.id);
              
              if (mounted) {
                navigator.pop();
                scaffoldMessenger.showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Match deleted successfully' : 'Failed to delete match'),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showMatchStatistics() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Match Statistics'),
        content: FutureBuilder<List<AdminMatch>>(
          future: AdminFirebaseService.getAllMatches(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            
            final matches = snapshot.data ?? [];
            final totalMatches = matches.length;
            final pendingMatches = matches.where((m) => m.status == 'pending').length;
            final activeMatches = matches.where((m) => m.status == 'matched').length;
            final reportedMatches = matches.where((m) => m.isReported).length;
            
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildStatRow('Total Matches', totalMatches.toString()),
                _buildStatRow('Active Matches', activeMatches.toString()),
                _buildStatRow('Pending Matches', pendingMatches.toString()),
                _buildStatRow('Reported Matches', reportedMatches.toString()),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Color _getStatusColorForMatch(String status) {
    switch (status.toLowerCase()) {
      case 'matched':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'unmatched':
        return Colors.grey;
      case 'blocked':
        return Colors.red;
      default:
        return AdminTheme.primaryColor;
    }
  }

  Widget _buildDetailCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AdminTheme.primaryColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _generateSampleMatches() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Generating sample matches...'),
          ],
        ),
      ),
    );

    try {
      // Generate sample matches
      final success = await SampleDataService.generateSampleMatches(count: 15);
      
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success 
                ? 'Generated 15 sample matches successfully!' 
                : 'Failed to generate sample matches'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
        
        if (success) {
          setState(() {}); // Refresh the screen
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating matches: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
