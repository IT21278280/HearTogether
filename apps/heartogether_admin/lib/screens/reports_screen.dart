import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/admin_theme.dart';
import '../services/admin_firebase_service.dart';
import '../models/admin_models.dart';
import '../widgets/admin_widgets.dart';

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }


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
        backgroundColor: AdminTheme.lividBrown,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => _showReportStatistics(),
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
    return FutureBuilder<List<AdminReport>>(
      future: AdminFirebaseService.getAllReports(),
      builder: (context, snapshot) {
        final reports = snapshot.data ?? [];
        final totalReports = reports.length;
        final pendingReports = reports.where((r) => r.status == 'pending').length;
        final underReviewReports = reports.where((r) => r.status == 'under_review').length;
        final resolvedReports = reports.where((r) => r.status == 'resolved').length;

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
      },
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
    return Expanded(
      child: FutureBuilder<List<AdminReport>>(
        future: AdminFirebaseService.getAllReports(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AdminLoadingWidget(message: 'Loading reports...');
          }
          
          if (snapshot.hasError) {
            return AdminEmptyWidget(
              message: 'Error loading reports: ${snapshot.error}',
              icon: Icons.error,
              onRefresh: () => setState(() {}),
            );
          }
          
          final reports = snapshot.data ?? [];
          final filteredReports = _filterReports(reports);
          
          if (filteredReports.isEmpty) {
            return const AdminEmptyWidget(
              message: 'No reports found',
              icon: Icons.report_outlined,
            );
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredReports.length,
            itemBuilder: (context, index) {
              final report = filteredReports[index];
              return ReportListTile(
                report: report,
                onTap: () => _showReportDetails(report),
                onStatusChange: (status) => _updateReportStatus(report, status),
              );
            },
          );
        },
      ),
    );
  }
  
  List<AdminReport> _filterReports(List<AdminReport> reports) {
    return reports.where((report) {
      final matchesSearch = _searchQuery.isEmpty ||
          report.reportedUserId.toLowerCase().contains(_searchQuery) ||
          report.reporterName.toLowerCase().contains(_searchQuery) ||
          report.type.toLowerCase().contains(_searchQuery) ||
          report.reason.toLowerCase().contains(_searchQuery);
      
      final matchesStatus = _statusFilter == 'All' || report.status == _statusFilter.toLowerCase().replaceAll(' ', '_');
      final matchesType = _typeFilter == 'All' || report.type == _typeFilter;
      
      return matchesSearch && matchesStatus && matchesType;
    }).toList();
  }


  void _showReportStatistics() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Statistics'),
        content: FutureBuilder<List<AdminReport>>(
          future: AdminFirebaseService.getAllReports(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            
            final reports = snapshot.data ?? [];
            final totalReports = reports.length;
            final pendingReports = reports.where((r) => r.status == 'pending').length;
            final underReviewReports = reports.where((r) => r.status == 'under_review').length;
            final resolvedReports = reports.where((r) => r.status == 'resolved').length;
            final userReports = reports.where((r) => r.type == 'user').length;
            final postReports = reports.where((r) => r.type == 'post').length;
            
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildStatRow('Total Reports', totalReports.toString()),
                _buildStatRow('Pending', pendingReports.toString()),
                _buildStatRow('Under Review', underReviewReports.toString()),
                _buildStatRow('Resolved', resolvedReports.toString()),
                const Divider(),
                _buildStatRow('User Reports', userReports.toString()),
                _buildStatRow('Post Reports', postReports.toString()),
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

  void _showReportDetails(AdminReport report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Type', report.type),
              _buildDetailRow('Reported User', report.reportedUserId),
              _buildDetailRow('Reported By', report.reporterName),
              _buildDetailRow('Reason', report.reason),
              _buildDetailRow('Description', report.description),
              _buildDetailRow('Status', report.status),
              _buildDetailRow('Type', report.type),
              _buildDetailRow('Created', _formatDate(report.createdAt)),
              if (report.adminNotes?.isNotEmpty == true) ...[
                const Divider(),
                _buildDetailRow('Admin Notes', report.adminNotes ?? ''),
              ],
            ],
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
              _showStatusUpdateDialog(report);
            },
            child: const Text('Update Status'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
  
  void _showStatusUpdateDialog(AdminReport report) {
    String selectedStatus = report.status;
    final notesController = TextEditingController(text: report.adminNotes ?? '');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Report Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
              items: ['pending', 'under_review', 'resolved']
                  .map((status) => DropdownMenuItem(
                        value: status,
                        child: Text(status.replaceAll('_', ' ').toUpperCase()),
                      ))
                  .toList(),
              onChanged: (value) => selectedStatus = value ?? selectedStatus,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Admin Notes',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              final success = await AdminFirebaseService.updateReportStatus(
                report.id,
                selectedStatus,
              );
              
              if (mounted) {
                navigator.pop();
                scaffoldMessenger.showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Report updated successfully' : 'Failed to update report'),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
  
  void _updateReportStatus(AdminReport report, String status) async {
    final success = await AdminFirebaseService.updateReportStatus(report.id, status);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Report status updated' : 'Failed to update status'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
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
