import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/admin_theme.dart';
import '../services/admin_firebase_service.dart';
import '../models/admin_models.dart';
import '../widgets/admin_widgets.dart';

class PostsScreen extends StatefulWidget {
  const PostsScreen({super.key});

  @override
  State<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends State<PostsScreen> {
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
          'Posts Management',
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
            onPressed: () => _showPostStatistics(),
            icon: const Icon(Icons.analytics),
            tooltip: 'View Statistics',
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: _showCreatePostDialog,
            icon: const Icon(Icons.add),
            label: const Text('New Post'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminTheme.primaryBlue,
              foregroundColor: AdminTheme.white,
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
        child: Column(
          children: [
            _buildSearchAndFilters(),
            const SizedBox(height: 8),
            Expanded(
              child: FutureBuilder<List<AdminPost>>(
                future: AdminFirebaseService.getAllPosts(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const AdminLoadingWidget(message: 'Loading posts...');
                  }
                  
                  if (snapshot.hasError) {
                    return AdminEmptyWidget(
                      message: 'Error loading posts: ${snapshot.error}',
                      icon: Icons.error,
                      onRefresh: () => setState(() {}),
                    );
                  }
                  
                  final posts = snapshot.data ?? [];
                  final filteredPosts = _filterPosts(posts);
                  
                  if (filteredPosts.isEmpty) {
                    return const AdminEmptyWidget(
                      message: 'No posts found',
                      icon: Icons.article_outlined,
                    );
                  }
                  
                  return _buildPostsTable(filteredPosts);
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
      margin: EdgeInsets.symmetric(
        horizontal: AdminTheme.getResponsivePadding(context),
        vertical: 8,
      ),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          decoration: BoxDecoration(
            gradient: AdminTheme.cardGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: EdgeInsets.all(AdminTheme.getResponsivePadding(context)),
          child: AdminTheme.isMobile(context)
              ? _buildMobileFilters()
              : _buildDesktopFilters(),
        ),
      ),
    );
  }

  Widget _buildMobileFilters() {
    return Column(
      children: [
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search posts...',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AdminTheme.lightBlue),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AdminTheme.primaryBlue, width: 2),
            ),
          ),
          onChanged: (value) {
            setState(() {
              _searchQuery = value.toLowerCase();
            });
          },
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: AdminTheme.lightBlue),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButton<String>(
                  value: _statusFilter,
                  isExpanded: true,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(value: 'All', child: Text('All Status')),
                    DropdownMenuItem(value: 'published', child: Text('Published')),
                    DropdownMenuItem(value: 'draft', child: Text('Draft')),
                    DropdownMenuItem(value: 'archived', child: Text('Archived')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _statusFilter = value ?? 'All';
                    });
                  },
                ),
              ),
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
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminTheme.lightBlue,
                foregroundColor: AdminTheme.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDesktopFilters() {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search posts by title, author, or content...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AdminTheme.lightBlue),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AdminTheme.primaryBlue, width: 2),
              ),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value.toLowerCase();
              });
            },
          ),
        ),
        const SizedBox(width: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: AdminTheme.lightBlue),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButton<String>(
            value: _statusFilter,
            underline: const SizedBox(),
            items: const [
              DropdownMenuItem(value: 'All', child: Text('All Status')),
              DropdownMenuItem(value: 'published', child: Text('Published')),
              DropdownMenuItem(value: 'draft', child: Text('Draft')),
              DropdownMenuItem(value: 'archived', child: Text('Archived')),
            ],
            onChanged: (value) {
              setState(() {
                _statusFilter = value ?? 'All';
              });
            },
          ),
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
          style: ElevatedButton.styleFrom(
            backgroundColor: AdminTheme.lightBlue,
            foregroundColor: AdminTheme.white,
          ),
        ),
      ],
    );
  }

  List<AdminPost> _filterPosts(List<AdminPost> posts) {
    return posts.where((post) {
      final matchesSearch = _searchQuery.isEmpty ||
          post.title.toLowerCase().contains(_searchQuery) ||
          post.authorName.toLowerCase().contains(_searchQuery) ||
          post.content.toLowerCase().contains(_searchQuery);
      
      final matchesStatus = _statusFilter == 'All' || post.status == _statusFilter;
      
      return matchesSearch && matchesStatus;
    }).toList();
  }

  Widget _buildPostsTable(List<AdminPost> posts) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: AdminTheme.getResponsivePadding(context),
      ),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          decoration: BoxDecoration(
            gradient: AdminTheme.cardGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(AdminTheme.getResponsivePadding(context)),
                child: AdminTheme.isMobile(context)
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Posts (${posts.length})',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AdminTheme.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildStatsChips(posts),
                        ],
                      )
                    : Row(
                        children: [
                          Text(
                            'Posts (${posts.length})',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AdminTheme.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          _buildStatsChips(posts),
                        ],
                      ),
              ),
              Divider(height: 1, color: AdminTheme.lightBlue.withValues(alpha: 0.3)),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.all(AdminTheme.getResponsivePadding(context)),
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    return _buildPostCard(post);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsChips(List<AdminPost> posts) {
    final published = posts.where((p) => p.status == 'published').length;
    final drafts = posts.where((p) => p.status == 'draft').length;
    final reported = posts.where((p) => p.isReported).length;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AdminTheme.success.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AdminTheme.success.withValues(alpha: 0.3)),
          ),
          child: Text(
            'Published: $published',
            style: const TextStyle(
              color: AdminTheme.success,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AdminTheme.warning.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AdminTheme.warning.withValues(alpha: 0.3)),
          ),
          child: Text(
            'Drafts: $drafts',
            style: const TextStyle(
              color: AdminTheme.warning,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (reported > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AdminTheme.error.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AdminTheme.error.withValues(alpha: 0.3)),
            ),
            child: Text(
              'Reported: $reported',
              style: const TextStyle(
                color: AdminTheme.error,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPostCard(AdminPost post) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AdminTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminTheme.lightBlue.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: AdminTheme.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(AdminTheme.getResponsivePadding(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminTheme.isMobile(context)
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AdminTheme.black,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        post.content,
                        style: const TextStyle(
                          color: AdminTheme.darkGray,
                          fontSize: 14,
                          height: 1.5,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildStatusChip(post.status),
                          if (post.isReported) _buildReportedBadge(),
                        ],
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AdminTheme.black,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              post.content,
                              style: const TextStyle(
                                color: AdminTheme.darkGray,
                                fontSize: 14,
                                height: 1.5,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildStatusChip(post.status),
                          const SizedBox(height: 8),
                          if (post.isReported) _buildReportedBadge(),
                        ],
                      ),
                    ],
                  ),
            const SizedBox(height: 12),
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AdminTheme.cadillac,
                  child: Text(
                    post.authorName.isNotEmpty ? post.authorName[0].toUpperCase() : 'U',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                Text(post.authorName),
                const Spacer(),
                Text(
                  post.category,
                  style: const TextStyle(
                    color: AdminTheme.buccaneer,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  _formatDate(post.createdAt),
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.favorite, size: 16, color: Colors.red[300]),
                const SizedBox(width: 4),
                Text('${post.likesCount}'),
                const SizedBox(width: 16),
                Icon(Icons.comment, size: 16, color: Colors.blue[300]),
                const SizedBox(width: 4),
                Text('${post.commentsCount}'),
                const Spacer(),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, size: 18),
                      onPressed: () => _showEditPostDialog(post),
                      tooltip: 'Edit Post',
                    ),
                    IconButton(
                      icon: const Icon(Icons.visibility, size: 18),
                      onPressed: () => _showViewPostDialog(post),
                      tooltip: 'View Post',
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                      onPressed: () => _confirmDeletePost(post),
                      tooltip: 'Delete Post',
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

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status) {
      case 'published':
        color = AdminTheme.success;
        break;
      case 'draft':
        color = AdminTheme.warning;
        break;
      case 'archived':
        color = AdminTheme.darkGray;
        break;
      default:
        color = AdminTheme.primaryBlue;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildReportedBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AdminTheme.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AdminTheme.error.withValues(alpha: 0.3)),
      ),
      child: const Text(
        'REPORTED',
        style: TextStyle(
          color: AdminTheme.error,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showPostStatistics() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Post Statistics'),
        content: FutureBuilder<List<AdminPost>>(
          future: AdminFirebaseService.getAllPosts(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            
            final posts = snapshot.data ?? [];
            final totalPosts = posts.length;
            final publishedPosts = posts.where((p) => p.status == 'published').length;
            final draftPosts = posts.where((p) => p.status == 'draft').length;
            final reportedPosts = posts.where((p) => p.isReported).length;
            final totalLikes = posts.fold<int>(0, (sum, p) => sum + p.likesCount);
            
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildStatRow('Total Posts', totalPosts.toString()),
                _buildStatRow('Published', publishedPosts.toString()),
                _buildStatRow('Drafts', draftPosts.toString()),
                _buildStatRow('Reported', reportedPosts.toString()),
                _buildStatRow('Total Likes', totalLikes.toString()),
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

  void _showCreatePostDialog() {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    final authorController = TextEditingController();
    String selectedCategory = 'General';
    String selectedStatus = 'draft';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Post'),
        content: SizedBox(
          width: 500,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value?.isEmpty == true ? 'Title is required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: contentController,
                  decoration: const InputDecoration(
                    labelText: 'Content *',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 4,
                  validator: (value) => value?.isEmpty == true ? 'Content is required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: authorController,
                  decoration: const InputDecoration(
                    labelText: 'Author Name *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value?.isEmpty == true ? 'Author name is required' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                        ),
                        items: ['General', 'Announcement', 'Advice', 'Event', 'Education']
                            .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                            .toList(),
                        onChanged: (value) => selectedCategory = value ?? 'General',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(),
                        ),
                        items: ['draft', 'published']
                            .map((status) => DropdownMenuItem(value: status, child: Text(status.toUpperCase())))
                            .toList(),
                        onChanged: (value) => selectedStatus = value ?? 'draft',
                      ),
                    ),
                  ],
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
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final navigator = Navigator.of(context);
                final scaffoldMessenger = ScaffoldMessenger.of(context);
                
                final postData = <String, dynamic>{
                  'title': titleController.text.trim(),
                  'content': contentController.text.trim(),
                  'authorId': 'admin_001', // Default admin ID
                  'authorName': authorController.text.trim(),
                  'category': selectedCategory,
                  'status': selectedStatus,
                  'tags': <String>[],
                };
                
                // Remove any empty string values
                postData.removeWhere((key, value) => 
                  value is String && value.isEmpty);
                
                final success = await AdminFirebaseService.createPost(postData);
                
                if (mounted) {
                  navigator.pop();
                  setState(() {}); // Refresh the posts list
                  scaffoldMessenger.showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(
                            success ? Icons.check_circle : Icons.error,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(success ? 'Post created successfully' : 'Failed to create post'),
                        ],
                      ),
                      backgroundColor: success ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  );
                }
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showEditPostDialog(AdminPost post) {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: post.title);
    final contentController = TextEditingController(text: post.content);
    final authorController = TextEditingController(text: post.authorName);
    String selectedCategory = post.category;
    String selectedStatus = post.status;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Post'),
        content: SizedBox(
          width: 500,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value?.isEmpty == true ? 'Title is required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: contentController,
                  decoration: const InputDecoration(
                    labelText: 'Content *',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 4,
                  validator: (value) => value?.isEmpty == true ? 'Content is required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: authorController,
                  decoration: const InputDecoration(
                    labelText: 'Author Name *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value?.isEmpty == true ? 'Author name is required' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                        ),
                        items: ['General', 'Announcement', 'Advice', 'Event', 'Education']
                            .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                            .toList(),
                        onChanged: (value) => selectedCategory = value ?? selectedCategory,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(),
                        ),
                        items: ['draft', 'published', 'archived']
                            .map((status) => DropdownMenuItem(value: status, child: Text(status.toUpperCase())))
                            .toList(),
                        onChanged: (value) => selectedStatus = value ?? selectedStatus,
                      ),
                    ),
                  ],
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
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final navigator = Navigator.of(context);
                final scaffoldMessenger = ScaffoldMessenger.of(context);
                
                final updateData = <String, dynamic>{
                  'title': titleController.text.trim(),
                  'content': contentController.text.trim(),
                  'authorName': authorController.text.trim(),
                  'category': selectedCategory,
                  'status': selectedStatus,
                  'tags': <String>[],
                };
                
                // Remove any empty string values
                updateData.removeWhere((key, value) => 
                  value is String && value.isEmpty);
                
                final success = await AdminFirebaseService.updatePost(post.id, updateData);
                
                if (mounted) {
                  navigator.pop();
                  scaffoldMessenger.showSnackBar(
                    SnackBar(
                      content: Text(success ? 'Post updated successfully' : 'Failed to update post'),
                      backgroundColor: success ? Colors.green : Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showViewPostDialog(AdminPost post) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(post.title),
        content: SizedBox(
          width: 600,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AdminTheme.cadillac,
                    child: Text(
                      post.authorName.isNotEmpty ? post.authorName[0].toUpperCase() : 'U',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        _formatDate(post.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  _buildStatusChip(post.status),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AdminTheme.ronchi.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AdminTheme.ronchi),
                ),
                child: Text(post.category),
              ),
              const SizedBox(height: 16),
              Text(post.content),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.favorite, color: Colors.red[300]),
                  const SizedBox(width: 4),
                  Text('${post.likesCount} likes'),
                  const SizedBox(width: 16),
                  Icon(Icons.comment, color: Colors.blue[300]),
                  const SizedBox(width: 4),
                  Text('${post.commentsCount} comments'),
                ],
              ),
              if (post.isReported) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'REPORTED POST',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (post.reportReason != null)
                        Text('Reason: ${post.reportReason}'),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          if (post.isReported)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _handleReportedPost(post);
              },
              child: const Text('Handle Report', style: TextStyle(color: Colors.red)),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _handleReportedPost(AdminPost post) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Handle Reported Post'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Post: "${post.title}"'),
            const SizedBox(height: 8),
            Text('Author: ${post.authorName}'),
            const SizedBox(height: 8),
            if (post.reportReason != null)
              Text('Report Reason: ${post.reportReason}'),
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
            onPressed: () async {
              final navigator = Navigator.of(context);
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              
              final success = await AdminFirebaseService.updatePost(post.id, {
                'isReported': false,
              });
              
              if (mounted) {
                navigator.pop();
                scaffoldMessenger.showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Report dismissed' : 'Failed to dismiss report'),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Dismiss Report'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              _confirmDeletePost(post);
            },
            child: const Text('Delete Post'),
          ),
        ],
      ),
    );
  }

  void _confirmDeletePost(AdminPost post) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Post'),
        content: Text(
          'Are you sure you want to delete "${post.title}"? This action cannot be undone.',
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
              
              final success = await AdminFirebaseService.deletePost(post.id);
              
              if (mounted) {
                navigator.pop();
                scaffoldMessenger.showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Post deleted successfully' : 'Failed to delete post'),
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
