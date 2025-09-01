import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/admin_theme.dart';

class PostsScreen extends StatefulWidget {
  const PostsScreen({super.key});

  @override
  State<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends State<PostsScreen> {
  String _searchQuery = '';
  String _statusFilter = 'All';
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _posts = [
    {
      'id': '1',
      'title': 'Welcome to HearTogether Community',
      'content': 'Building meaningful connections in the hearing-impaired community through shared experiences and mutual support.',
      'author': 'Admin Team',
      'authorAvatar': 'https://via.placeholder.com/40',
      'date': DateTime.now().subtract(const Duration(hours: 2)),
      'status': 'Published',
      'likes': 45,
      'comments': 12,
      'tags': ['community', 'welcome'],
      'category': 'Announcement',
    },
    {
      'id': '2', 
      'title': 'Effective Communication Tips for Dating',
      'content': 'Learn how to communicate effectively using sign language, text, and visual cues to build stronger relationships.',
      'author': 'Dr. Sarah Johnson',
      'authorAvatar': 'https://via.placeholder.com/40',
      'date': DateTime.now().subtract(const Duration(hours: 5)),
      'status': 'Published',
      'likes': 32,
      'comments': 8,
      'tags': ['communication', 'dating', 'tips'],
      'category': 'Advice',
    },
    {
      'id': '3',
      'title': 'Monthly Community Meetup - February',
      'content': 'Join us for our monthly in-person meetup to connect with other community members and share experiences.',
      'author': 'Mike Chen',
      'authorAvatar': 'https://via.placeholder.com/40',
      'date': DateTime.now().subtract(const Duration(days: 1)),
      'status': 'Draft',
      'likes': 0,
      'comments': 0,
      'tags': ['event', 'meetup'],
      'category': 'Event',
    },
    {
      'id': '4',
      'title': 'Understanding Different Types of Hearing Loss',
      'content': 'A comprehensive guide to understanding various types of hearing loss and how they affect daily communication.',
      'author': 'Dr. Priya Patel',
      'authorAvatar': 'https://via.placeholder.com/40',
      'date': DateTime.now().subtract(const Duration(days: 3)),
      'status': 'Published',
      'likes': 67,
      'comments': 15,
      'tags': ['education', 'hearing-loss'],
      'category': 'Education',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts Management'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Dashboard',
          onPressed: () => context.go('/dashboard'),
        ),
        actions: [
          Tooltip(
            message: 'Create new community post',
            child: ElevatedButton.icon(
              onPressed: _showCreatePostDialog,
              icon: const Icon(Icons.add),
              label: const Text('New Post'),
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
              _buildPostsTable(),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildStatsCards() {
    final totalPosts = _posts.length;
    final publishedPosts = _posts.where((p) => p['status'] == 'Published').length;
    final draftPosts = _posts.where((p) => p['status'] == 'Draft').length;
    final totalLikes = _posts.fold<int>(0, (sum, p) => sum + (p['likes'] as int));

    return Row(
      children: [
        Expanded(child: _buildStatCard('Total Posts', totalPosts.toString(), Icons.article, AdminTheme.primaryGradient)),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Published', publishedPosts.toString(), Icons.publish, AdminTheme.goldGradient)),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Drafts', draftPosts.toString(), Icons.drafts, const LinearGradient(colors: [Colors.orange, Colors.deepOrange]))),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Total Likes', totalLikes.toString(), Icons.favorite, const LinearGradient(colors: [Colors.pink, Colors.red]))),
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
                  hintText: 'Search posts by title, author, or content...',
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
                DropdownMenuItem(value: 'Published', child: Text('Published')),
                DropdownMenuItem(value: 'Draft', child: Text('Draft')),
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
      ),
    );
  }

  Widget _buildPostsTable() {
    final filteredPosts = _posts.where((post) {
      final matchesSearch = _searchQuery.isEmpty ||
          post['title'].toString().toLowerCase().contains(_searchQuery) ||
          post['author'].toString().toLowerCase().contains(_searchQuery) ||
          post['content'].toString().toLowerCase().contains(_searchQuery);
      
      final matchesStatus = _statusFilter == 'All' || post['status'] == _statusFilter;
      
      return matchesSearch && matchesStatus;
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
                    'Posts (${filteredPosts.length})',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  Text(
                    'Showing ${filteredPosts.length} of ${_posts.length} posts',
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
                      DataColumn(label: Text('Title')),
                      DataColumn(label: Text('Author')),
                      DataColumn(label: Text('Category')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Date')),
                      DataColumn(label: Text('Engagement')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: filteredPosts.map((post) => DataRow(
                      cells: [
                        DataCell(
                          SizedBox(
                            width: 200,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  post['title'],
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  post['content'],
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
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
                                  post['author'].toString().substring(0, 1).toUpperCase(),
                                  style: const TextStyle(fontSize: 10, color: Colors.white),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(post['author']),
                            ],
                          ),
                        ),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AdminTheme.ronchi.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AdminTheme.ronchi),
                            ),
                            child: Text(
                              post['category'],
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: post['status'] == 'Published' 
                                  ? Colors.green.withValues(alpha: 0.1)
                                  : Colors.orange.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: post['status'] == 'Published' 
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                            ),
                            child: Text(
                              post['status'],
                              style: TextStyle(
                                color: post['status'] == 'Published' 
                                    ? Colors.green[700]
                                    : Colors.orange[700],
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        DataCell(Text(_formatDate(post['date']))),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.favorite, size: 16, color: Colors.red[300]),
                              const SizedBox(width: 4),
                              Text('${post['likes']}'),
                              const SizedBox(width: 12),
                              Icon(Icons.comment, size: 16, color: Colors.blue[300]),
                              const SizedBox(width: 4),
                              Text('${post['comments']}'),
                            ],
                          ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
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
                                onPressed: () => _showDeleteConfirmation(post),
                                tooltip: 'Delete Post',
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

  void _showCreatePostDialog() {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    final authorController = TextEditingController();
    String selectedCategory = 'Announcement';
    String selectedStatus = 'Draft';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Post'),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: contentController,
                decoration: const InputDecoration(
                  labelText: 'Content',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: authorController,
                decoration: const InputDecoration(
                  labelText: 'Author',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: ['Announcement', 'Advice', 'Event', 'Education']
                          .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                          .toList(),
                      onChanged: (value) => selectedCategory = value ?? 'Announcement',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: ['Draft', 'Published']
                          .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                          .toList(),
                      onChanged: (value) => selectedStatus = value ?? 'Draft',
                    ),
                  ),
                ],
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
              if (titleController.text.isNotEmpty && contentController.text.isNotEmpty) {
                setState(() {
                  _posts.add({
                    'id': DateTime.now().millisecondsSinceEpoch.toString(),
                    'title': titleController.text,
                    'content': contentController.text,
                    'author': authorController.text.isEmpty ? 'Anonymous' : authorController.text,
                    'authorAvatar': 'https://via.placeholder.com/40',
                    'date': DateTime.now(),
                    'status': selectedStatus,
                    'likes': 0,
                    'comments': 0,
                    'tags': [],
                    'category': selectedCategory,
                  });
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Post created successfully!')),
                );
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showEditPostDialog(Map<String, dynamic> post) {
    final titleController = TextEditingController(text: post['title']);
    final contentController = TextEditingController(text: post['content']);
    final authorController = TextEditingController(text: post['author']);
    String selectedCategory = post['category'];
    String selectedStatus = post['status'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Post'),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: contentController,
                decoration: const InputDecoration(
                  labelText: 'Content',
                  border: OutlineInputBorder(),
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: authorController,
                decoration: const InputDecoration(
                  labelText: 'Author',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: ['Announcement', 'Advice', 'Event', 'Education']
                          .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                          .toList(),
                      onChanged: (value) => selectedCategory = value ?? selectedCategory,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: ['Draft', 'Published']
                          .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                          .toList(),
                      onChanged: (value) => selectedStatus = value ?? selectedStatus,
                    ),
                  ),
                ],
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
                final index = _posts.indexWhere((p) => p['id'] == post['id']);
                if (index != -1) {
                  _posts[index] = {
                    ..._posts[index],
                    'title': titleController.text,
                    'content': contentController.text,
                    'author': authorController.text,
                    'category': selectedCategory,
                    'status': selectedStatus,
                  };
                }
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Post updated successfully!')),
              );
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showViewPostDialog(Map<String, dynamic> post) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(post['title']),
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
                      post['author'].toString().substring(0, 1).toUpperCase(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post['author'],
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        _formatDate(post['date']),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AdminTheme.ronchi.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AdminTheme.ronchi),
                    ),
                    child: Text(post['category']),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(post['content']),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.favorite, color: Colors.red[300]),
                  const SizedBox(width: 4),
                  Text('${post['likes']} likes'),
                  const SizedBox(width: 16),
                  Icon(Icons.comment, color: Colors.blue[300]),
                  const SizedBox(width: 4),
                  Text('${post['comments']} comments'),
                ],
              ),
            ],
          ),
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

  void _showDeleteConfirmation(Map<String, dynamic> post) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Post'),
        content: Text('Are you sure you want to delete "${post['title']}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _posts.removeWhere((p) => p['id'] == post['id']);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Post deleted successfully!')),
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
