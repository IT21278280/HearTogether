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
          onPressed: () => context.go('/dashboard'),
        ),
        actions: [
          ElevatedButton.icon(
            onPressed: _showCreateReportDialog,
            icon: const Icon(Icons.add),
            label: const Text('New Report'),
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
    final reportedUserController = TextEditingController();
    final reportedByController = TextEditingController();
    final reasonController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedType = 'Inappropriate Content';
    String selectedPriority = 'Medium';
    String selectedStatus = 'Pending';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Report'),
        content: SizedBox(
          width: 600,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: reportedUserController,
                        decoration: const InputDecoration(
                          labelText: 'Reported User',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: reportedByController,
                        decoration: const InputDecoration(
                          labelText: 'Reported By',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedType,
                        decoration: const InputDecoration(
                          labelText: 'Report Type',
                          border: OutlineInputBorder(),
                        ),
                        items: ['Inappropriate Content', 'Harassment', 'Fake Profile', 'Spam']
                            .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                            .toList(),
                        onChanged: (value) => selectedType = value ?? 'Inappropriate Content',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedPriority,
                        decoration: const InputDecoration(
                          labelText: 'Priority',
                          border: OutlineInputBorder(),
                        ),
                        items: ['High', 'Medium', 'Low']
                            .map((priority) => DropdownMenuItem(value: priority, child: Text(priority)))
                            .toList(),
                        onChanged: (value) => selectedPriority = value ?? 'Medium',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: reasonController,
                  decoration: const InputDecoration(
                    labelText: 'Reason',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 4,
                ),
              ],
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
              if (reportedUserController.text.isNotEmpty && reasonController.text.isNotEmpty) {
                setState(() {
                  _reports.add({
                    'id': DateTime.now().millisecondsSinceEpoch.toString(),
                    'type': selectedType,
                    'reportedUser': reportedUserController.text,
                    'reportedBy': reportedByController.text.isEmpty ? 'Anonymous' : reportedByController.text,
                    'reason': reasonController.text,
                    'description': descriptionController.text,
                    'date': DateTime.now(),
                    'status': selectedStatus,
                    'priority': selectedPriority,
                    'evidence': [],
                    'adminNotes': '',
                  });
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Report created successfully!')),
                );
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showEditReportDialog(Map<String, dynamic> report) {
    final adminNotesController = TextEditingController(text: report['adminNotes']);
    String selectedStatus = report['status'];
    String selectedPriority = report['priority'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Report'),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: ['Pending', 'Under Review', 'Resolved']
                          .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                          .toList(),
                      onChanged: (value) => selectedStatus = value ?? selectedStatus,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: selectedPriority,
                      decoration: const InputDecoration(
                        labelText: 'Priority',
                        border: OutlineInputBorder(),
                      ),
                      items: ['High', 'Medium', 'Low']
                          .map((priority) => DropdownMenuItem(value: priority, child: Text(priority)))
                          .toList(),
                      onChanged: (value) => selectedPriority = value ?? selectedPriority,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: adminNotesController,
                decoration: const InputDecoration(
                  labelText: 'Admin Notes',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                final index = _reports.indexWhere((r) => r['id'] == report['id']);
                if (index != -1) {
                  _reports[index] = {
                    ..._reports[index],
                    'status': selectedStatus,
                    'priority': selectedPriority,
                    'adminNotes': adminNotesController.text,
                  };
                }
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Report updated successfully!')),
              );
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showViewReportDialog(Map<String, dynamic> report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Report: ${report['type']}'),
        content: SizedBox(
          width: 600,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildReportDetailRow('Reported User', report['reportedUser']),
                _buildReportDetailRow('Reported By', report['reportedBy']),
                _buildReportDetailRow('Type', report['type']),
                _buildReportDetailRow('Priority', report['priority']),
                _buildReportDetailRow('Status', report['status']),
                _buildReportDetailRow('Date', _formatDate(report['date'])),
                const SizedBox(height: 16),
                const Text('Reason:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(report['reason']),
                const SizedBox(height: 16),
                const Text('Description:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(report['description']),
                if (report['adminNotes'].isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Admin Notes:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(report['adminNotes']),
                ],
                if (report['evidence'].isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Evidence:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...report['evidence'].map<Widget>((evidence) => 
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.attachment, size: 16),
                          const SizedBox(width: 8),
                          Text(evidence),
                        ],
                      ),
                    ),
                  ),
                ],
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
              _showEditReportDialog(report);
            },
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  Widget _buildReportDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(Map<String, dynamic> report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Report'),
        content: Text('Are you sure you want to delete this report for "${report['reportedUser']}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _reports.removeWhere((r) => r['id'] == report['id']);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Report deleted successfully!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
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
