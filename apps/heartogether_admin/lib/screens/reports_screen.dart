import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/admin_theme.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _searchQuery = '';
  String _statusFilter = 'All';
  String _typeFilter = 'All';
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _reports = [
    {
      'id': '1',
      'type': 'Inappropriate Content',
      'reportedUser': 'john_doe',
      'reportedBy': 'sarah_smith',
      'reason': 'Posted inappropriate photos in profile',
      'description': 'User has uploaded photos that violate community guidelines regarding appropriate content.',
      'date': DateTime.now().subtract(const Duration(hours: 2)),
      'status': 'Pending',
      'priority': 'High',
      'evidence': ['screenshot1.jpg', 'screenshot2.jpg'],
      'adminNotes': '',
    },
    {
      'id': '2',
      'type': 'Harassment',
      'reportedUser': 'mike_wilson',
      'reportedBy': 'emma_jones',
      'reason': 'Sending unwanted messages',
      'description': 'User continues to send messages after being blocked and uses inappropriate language.',
      'date': DateTime.now().subtract(const Duration(hours: 5)),
      'status': 'Under Review',
      'priority': 'High',
      'evidence': ['chat_log.txt'],
      'adminNotes': 'Reviewing chat history and user behavior patterns.',
    },
    {
      'id': '3',
      'type': 'Fake Profile',
      'reportedUser': 'fake_user123',
      'reportedBy': 'alex_brown',
      'reason': 'Using stolen photos',
      'description': 'Profile appears to be using photos from a social media influencer without permission.',
      'date': DateTime.now().subtract(const Duration(days: 1)),
      'status': 'Resolved',
      'priority': 'Medium',
      'evidence': ['comparison.jpg'],
      'adminNotes': 'Profile verified as fake. Account suspended and user notified.',
    },
    {
      'id': '4',
      'type': 'Spam',
      'reportedUser': 'spammer_bot',
      'reportedBy': 'lisa_garcia',
      'reason': 'Sending promotional messages',
      'description': 'User is mass messaging people with promotional content for external services.',
      'date': DateTime.now().subtract(const Duration(days: 2)),
      'status': 'Pending',
      'priority': 'Low',
      'evidence': ['spam_messages.txt'],
      'adminNotes': '',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports Management'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Dashboard',
          onPressed: () => context.go('/dashboard'),
        ),
        actions: [
          Tooltip(
            message: 'Create new report entry',
            child: ElevatedButton.icon(
              onPressed: _showCreateReportDialog,
              icon: const Icon(Icons.add),
              label: const Text('New Report'),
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
              _buildReportsTable(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsCards() {
    final totalReports = _reports.length;
    final pendingReports = _reports.where((r) => r['status'] == 'Pending').length;
    final underReviewReports = _reports.where((r) => r['status'] == 'Under Review').length;
    final resolvedReports = _reports.where((r) => r['status'] == 'Resolved').length;

    return Row(
      children: [
        Expanded(child: _buildStatCard('Total Reports', totalReports.toString(), Icons.report, AdminTheme.primaryGradient)),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Pending', pendingReports.toString(), Icons.pending, const LinearGradient(colors: [Colors.orange, Colors.deepOrange]))),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Under Review', underReviewReports.toString(), Icons.rate_review, const LinearGradient(colors: [Colors.blue, Colors.indigo]))),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Resolved', resolvedReports.toString(), Icons.check_circle, const LinearGradient(colors: [Colors.green, Colors.teal]))),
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
                  hintText: 'Search reports by user, type, or reason...',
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
                DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                DropdownMenuItem(value: 'Under Review', child: Text('Under Review')),
                DropdownMenuItem(value: 'Resolved', child: Text('Resolved')),
              ],
              onChanged: (value) {
                setState(() {
                  _statusFilter = value ?? 'All';
                });
              },
            ),
            const SizedBox(width: 16),
            DropdownButton<String>(
              value: _typeFilter,
              items: const [
                DropdownMenuItem(value: 'All', child: Text('All Types')),
                DropdownMenuItem(value: 'Inappropriate Content', child: Text('Inappropriate Content')),
                DropdownMenuItem(value: 'Harassment', child: Text('Harassment')),
                DropdownMenuItem(value: 'Fake Profile', child: Text('Fake Profile')),
                DropdownMenuItem(value: 'Spam', child: Text('Spam')),
              ],
              onChanged: (value) {
                setState(() {
                  _typeFilter = value ?? 'All';
                });
              },
            ),
            const SizedBox(width: 16),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _searchQuery = '';
                  _statusFilter = 'All';
                  _typeFilter = 'All';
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

  Widget _buildReportsTable() {
    final filteredReports = _reports.where((report) {
      final matchesSearch = _searchQuery.isEmpty ||
          report['reportedUser'].toString().toLowerCase().contains(_searchQuery) ||
          report['reportedBy'].toString().toLowerCase().contains(_searchQuery) ||
          report['type'].toString().toLowerCase().contains(_searchQuery) ||
          report['reason'].toString().toLowerCase().contains(_searchQuery);
      
      final matchesStatus = _statusFilter == 'All' || report['status'] == _statusFilter;
      final matchesType = _typeFilter == 'All' || report['type'] == _typeFilter;
      
      return matchesSearch && matchesStatus && matchesType;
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
                    'Reports (${filteredReports.length})',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  Text(
                    'Showing ${filteredReports.length} of ${_reports.length} reports',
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
                      DataColumn(label: Text('Type')),
                      DataColumn(label: Text('Reported User')),
                      DataColumn(label: Text('Reported By')),
                      DataColumn(label: Text('Reason')),
                      DataColumn(label: Text('Priority')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Date')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: filteredReports.map((report) => DataRow(
                      cells: [
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getTypeColor(report['type']).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: _getTypeColor(report['type'])),
                            ),
                            child: Text(
                              report['type'],
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: Colors.red[300],
                                child: Text(
                                  report['reportedUser'].toString().substring(0, 1).toUpperCase(),
                                  style: const TextStyle(fontSize: 10, color: Colors.white),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(report['reportedUser']),
                            ],
                          ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: AdminTheme.cadillac,
                                child: Text(
                                  report['reportedBy'].toString().substring(0, 1).toUpperCase(),
                                  style: const TextStyle(fontSize: 10, color: Colors.white),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(report['reportedBy']),
                            ],
                          ),
                        ),
                        DataCell(
                          SizedBox(
                            width: 200,
                            child: Text(
                              report['reason'],
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getPriorityColor(report['priority']).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: _getPriorityColor(report['priority'])),
                            ),
                            child: Text(
                              report['priority'],
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getStatusColor(report['status']).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _getStatusColor(report['status'])),
                            ),
                            child: Text(
                              report['status'],
                              style: TextStyle(
                                color: _getStatusColor(report['status']),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        DataCell(Text(_formatDate(report['date']))),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.visibility, size: 18),
                                onPressed: () => _showViewReportDialog(report),
                                tooltip: 'View Report',
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit, size: 18),
                                onPressed: () => _showEditReportDialog(report),
                                tooltip: 'Edit Report',
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                                onPressed: () => _showDeleteConfirmation(report),
                                tooltip: 'Delete Report',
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

  Color _getTypeColor(String type) {
    switch (type) {
      case 'Inappropriate Content': return Colors.red;
      case 'Harassment': return Colors.purple;
      case 'Fake Profile': return Colors.orange;
      case 'Spam': return Colors.blue;
      default: return Colors.grey;
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'High': return Colors.red;
      case 'Medium': return Colors.orange;
      case 'Low': return Colors.green;
      default: return Colors.grey;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending': return Colors.orange;
      case 'Under Review': return Colors.blue;
      case 'Resolved': return Colors.green;
      default: return Colors.grey;
    }
  }

  void _showCreateReportDialog() {
    // Implementation for creating new report
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Create report functionality would be implemented here')),
    );
  }

  void _showEditReportDialog(Map<String, dynamic> report) {
    // Implementation for editing report
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edit report functionality would be implemented here')),
    );
  }

  void _showViewReportDialog(Map<String, dynamic> report) {
    // Implementation for viewing report
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('View report functionality would be implemented here')),
    );
  }

  void _showDeleteConfirmation(Map<String, dynamic> report) {
    // Implementation for deleting report
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Delete report functionality would be implemented here')),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inMinutes}m ago';
    }
  }
}
