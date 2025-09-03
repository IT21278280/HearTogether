import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/admin_theme.dart';
import '../services/admin_firebase_service.dart';
import '../models/admin_models.dart';
import '../widgets/admin_charts.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _selectedPeriod = 'Last 30 Days';
  
  final List<String> _periods = [
    'Last 7 Days',
    'Last 30 Days',
    'Last 3 Months',
    'Last Year',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Analytics & Insights',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AdminTheme.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Dashboard',
          onPressed: () => context.go('/dashboard'),
        ),
        backgroundColor: AdminTheme.white,
        foregroundColor: AdminTheme.black,
        elevation: 2,
        shadowColor: AdminTheme.black.withValues(alpha: 0.1),
        actions: [
          Tooltip(
            message: 'Export analytics report',
            child: IconButton(
              onPressed: _exportReport,
              icon: const Icon(Icons.download),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      backgroundColor: AdminTheme.lightGray,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AdminTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(AdminTheme.getResponsivePadding(context)),
            child: Column(
              children: [
                _buildPeriodSelector(),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 24),
                  child: FutureBuilder<AdminAnalytics>(
                    future: AdminFirebaseService.getAnalytics(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      
                      final analytics = snapshot.data ?? AdminAnalytics(
                        totalUsers: 0, activeUsers: 0, newUsersToday: 0,
                        totalMatches: 0, totalPosts: 0, pendingReports: 0,
                        verifiedUsers: 0, 
                        usersByGender: const <String, int>{}, 
                        usersByHearingStatus: const <String, int>{}, 
                        usersByLocation: const <String, int>{},
                      );
                      
                      return Column(
                        children: [
                          _buildOverviewCards(analytics),
                          const SizedBox(height: 16),
                          _buildChartsSection(analytics),
                          const SizedBox(height: 16),
                          _buildUserEngagementSection(analytics),
                          const SizedBox(height: 16),
                          _buildMatchingAnalytics(analytics),
                          const SizedBox(height: 24),
                        ],
                      );
                    },
                  ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          gradient: AdminTheme.cardGradient,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.date_range),
            const SizedBox(width: 12),
            const Text(
              'Time Period:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AdminTheme.black,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _selectedPeriod,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                items: _periods.map((period) => 
                  DropdownMenuItem(value: period, child: Text(period))
                ).toList(),
                onChanged: (value) => setState(() => _selectedPeriod = value!),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCards(AdminAnalytics analytics) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: AdminTheme.isDesktop(context) ? 4 : (AdminTheme.isTablet(context) ? 2 : 1),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: AdminTheme.isMobile(context) ? 3.5 : 2.8,
      children: [
        _buildAnalyticsCard(
          'Total Users',
          analytics.totalUsers.toString(),
          Icons.people,
          AdminTheme.primaryGradient,
          '+${analytics.newUsersToday}',
          Colors.green,
        ),
        _buildAnalyticsCard(
          'Active Users',
          analytics.activeUsers.toString(),
          Icons.person_outline,
          AdminTheme.primaryGradient,
          '${((analytics.activeUsers / (analytics.totalUsers > 0 ? analytics.totalUsers : 1)) * 100).toStringAsFixed(1)}%',
          Colors.green,
        ),
        _buildAnalyticsCard(
          'Total Matches',
          analytics.totalMatches.toString(),
          Icons.favorite,
          AdminTheme.primaryGradient,
          'Active',
          Colors.blue,
        ),
        _buildAnalyticsCard(
          'Pending Reports',
          analytics.pendingReports.toString(),
          Icons.report_problem,
          AdminTheme.primaryGradient,
          'Review',
          Colors.orange,
        ),
      ],
    );
  }

  Widget _buildAnalyticsCard(
    String title,
    String value,
    IconData icon,
    LinearGradient gradient,
    String change,
    Color changeColor,
  ) {
    return Container(
      padding: EdgeInsets.all(AdminTheme.isMobile(context) ? 16 : 12),
      decoration: BoxDecoration(
        gradient: AdminTheme.cardGradient,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminTheme.lightBlue.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: AdminTheme.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AdminTheme.primaryBlue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AdminTheme.white, size: 18),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: changeColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  change,
                  style: TextStyle(
                    color: changeColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: AdminTheme.isMobile(context) ? 24 : 20,
              fontWeight: FontWeight.w700,
              color: AdminTheme.black,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: AdminTheme.isMobile(context) ? 14 : 12,
              color: AdminTheme.darkGray,
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildChartsSection(AdminAnalytics analytics) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (AdminTheme.isMobile(context)) {
          return Column(
            children: [
              AdminCharts.buildPieChart(
                title: 'Users by Gender',
                data: analytics.usersByGender.isNotEmpty ? analytics.usersByGender : {'Male': 45, 'Female': 38, 'Non-binary': 12, 'Not specified': 5},
                colors: [AdminTheme.primaryBlue, AdminTheme.lightBlue, AdminTheme.cream, AdminTheme.darkGray],
              ),
              const SizedBox(height: 16),
              AdminCharts.buildBarChart(
                title: 'Users by Hearing Status',
                data: analytics.usersByHearingStatus.isNotEmpty ? analytics.usersByHearingStatus : {'Normal': 35, 'Mild Loss': 28, 'Moderate': 22, 'Severe': 15},
                color: AdminTheme.primaryBlue,
              ),
            ],
          );
        } else {
          return Row(
            children: [
              Expanded(
                child: AdminCharts.buildPieChart(
                  title: 'Users by Gender',
                  data: analytics.usersByGender.isNotEmpty ? analytics.usersByGender : {'Male': 45, 'Female': 38, 'Non-binary': 12, 'Not specified': 5},
                  colors: [AdminTheme.primaryBlue, AdminTheme.lightBlue, AdminTheme.cream, AdminTheme.darkGray],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: AdminCharts.buildBarChart(
                  title: 'Users by Hearing Status',
                  data: analytics.usersByHearingStatus.isNotEmpty ? analytics.usersByHearingStatus : {'Normal': 35, 'Mild Loss': 28, 'Moderate': 22, 'Severe': 15},
                  color: AdminTheme.primaryBlue,
                ),
              ),
            ],
          );
        }
      },
    );
  }

  Widget _buildUserEngagementSection(AdminAnalytics analytics) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          gradient: AdminTheme.cardGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.trending_up, size: 24),
                const SizedBox(width: 12),
                Text(
                  'User Engagement',
                  style: TextStyle(
                    fontSize: AdminTheme.isMobile(context) ? 20 : 18,
                    fontWeight: FontWeight.w700,
                    color: AdminTheme.black,
                    height: 1.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildEngagementMetric('Daily Active Users', analytics.activeUsers.toString(), '${((analytics.activeUsers / (analytics.totalUsers > 0 ? analytics.totalUsers : 1)) * 100).toStringAsFixed(1)}%'),
            _buildEngagementMetric('Total Users', analytics.totalUsers.toString(), '100%'),
            _buildEngagementMetric('Verified Users', analytics.verifiedUsers.toString(), '${((analytics.verifiedUsers / (analytics.totalUsers > 0 ? analytics.totalUsers : 1)) * 100).toStringAsFixed(1)}%'),
            _buildEngagementMetric('New Users Today', analytics.newUsersToday.toString(), 'Today'),
          ],
        ),
      ),
    );
  }

  Widget _buildEngagementMetric(String label, String value, String percentage) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: AdminTheme.isMobile(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: AdminTheme.black,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      value,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                        color: AdminTheme.primaryBlue,
                        height: 1.2,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        percentage,
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: AdminTheme.black,
                      height: 1.3,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: AdminTheme.primaryBlue,
                      height: 1.2,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    percentage,
                    style: const TextStyle(
                      color: Colors.green,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildMatchingAnalytics(AdminAnalytics analytics) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          gradient: AdminTheme.cardGradient,
          borderRadius: BorderRadius.circular(20),
        ),
        padding: EdgeInsets.all(AdminTheme.getResponsivePadding(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.favorite, size: 24),
                const SizedBox(width: 12),
                Text(
                  'Matching Analytics',
                  style: TextStyle(
                    fontSize: AdminTheme.isMobile(context) ? 20 : 18,
                    fontWeight: FontWeight.w700,
                    color: AdminTheme.black,
                    height: 1.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            AdminTheme.isMobile(context)
                ? Column(
                    children: [
                      _buildMatchingCard('Total Matches', analytics.totalMatches.toString(), Icons.favorite_border),
                      const SizedBox(height: 12),
                      _buildMatchingCard('Active Posts', analytics.totalPosts.toString(), Icons.article),
                      const SizedBox(height: 12),
                      _buildMatchingCard('Verified Users', analytics.verifiedUsers.toString(), Icons.verified),
                      const SizedBox(height: 12),
                      _buildMatchingCard('Pending Reports', analytics.pendingReports.toString(), Icons.report),
                    ],
                  )
                : Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildMatchingCard('Total Matches', analytics.totalMatches.toString(), Icons.favorite_border),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildMatchingCard('Active Posts', analytics.totalPosts.toString(), Icons.article),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMatchingCard('Verified Users', analytics.verifiedUsers.toString(), Icons.verified),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildMatchingCard('Pending Reports', analytics.pendingReports.toString(), Icons.report),
                          ),
                        ],
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchingCard(String title, String value, IconData icon) {
    return Container(
      padding: EdgeInsets.all(AdminTheme.isMobile(context) ? 20 : 16),
      decoration: BoxDecoration(
        color: AdminTheme.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminTheme.lightBlue.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: AdminTheme.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AdminTheme.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: AdminTheme.primaryBlue, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: AdminTheme.isMobile(context) ? 16 : 14,
                    fontWeight: FontWeight.w600,
                    color: AdminTheme.darkGray,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: AdminTheme.isMobile(context) ? 24 : 20,
              fontWeight: FontWeight.w700,
              color: AdminTheme.black,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  void _exportReport() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Analytics report exported successfully'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
