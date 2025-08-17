import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/posts_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/post_card.dart';
import '../../widgets/custom_text_field.dart';

class PostsScreen extends StatefulWidget {
  const PostsScreen({super.key});

  @override
  State<PostsScreen> createState() => _PostsScreenState();
}

class _PostsScreenState extends State<PostsScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  
  Map<String, String> _filters = {};
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    // Load posts when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PostsProvider>(context, listen: false).loadPosts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final postsProvider = Provider.of<PostsProvider>(context, listen: false);
    postsProvider.updateFilters(_filters);
  }

  void _clearFilters() {
    setState(() {
      _filters.clear();
    });
    final postsProvider = Provider.of<PostsProvider>(context, listen: false);
    postsProvider.clearFilters();
  }

  void _updateFilter(String key, String value) {
    setState(() {
      if (value.isEmpty) {
        _filters.remove(key);
      } else {
        _filters[key] = value;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Sparring Posts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              setState(() {
                _showFilters = !_showFilters;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search functionality
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(AppSizes.md),
            child: CustomTextField(
              controller: _searchController,
              labelText: 'Search posts...',
              prefixIcon: Icons.search,
              onChanged: (value) {
                // TODO: Implement search
              },
            ),
          ),
          
          // Filters section
          if (_showFilters) _buildFiltersSection(),
          
          // Profile avatars row
          _buildProfileAvatars(),
          
          // Posts list
          Expanded(
            child: Consumer<PostsProvider>(
              builder: (context, postsProvider, child) {
                if (postsProvider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  );
                }

                if (postsProvider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: AppSizes.md),
                        Text(
                          'Failed to load posts',
                          style: AppTextStyles.headline4.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                        const SizedBox(height: AppSizes.sm),
                        Text(
                          postsProvider.error!,
                          style: AppTextStyles.body2,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSizes.lg),
                        ElevatedButton(
                          onPressed: () {
                            postsProvider.loadPosts();
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (postsProvider.posts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.sports_martial_arts,
                          size: 64,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(height: AppSizes.md),
                        Text(
                          'No posts found',
                          style: AppTextStyles.headline4.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSizes.sm),
                        Text(
                          'Try adjusting your filters or create a new post!',
                          style: AppTextStyles.body2,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => postsProvider.loadPosts(),
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(AppSizes.md),
                    itemCount: postsProvider.posts.length,
                    itemBuilder: (context, index) {
                      final post = postsProvider.posts[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSizes.md),
                        child: PostCard(post: post),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'posts_fab',
        onPressed: () {
          Navigator.of(context).pushNamed('/create-post');
        },
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textLight,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        border: Border(
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Filters',
                style: AppTextStyles.headline4,
              ),
              const Spacer(),
              TextButton(
                onPressed: _clearFilters,
                child: const Text('Clear'),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          Wrap(
            spacing: AppSizes.sm,
            runSpacing: AppSizes.sm,
            children: [
              _buildFilterChip('Weight Class', 'weight_class'),
              _buildFilterChip('Level', 'level'),
              _buildFilterChip('Location', 'location_code'),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _applyFilters,
                  child: const Text('Apply Filters'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String key) {
    return FilterChip(
      label: Text(label),
      selected: _filters.containsKey(key),
      onSelected: (selected) {
        if (selected) {
          _showFilterDialog(label, key);
        } else {
          _updateFilter(key, '');
        }
      },
      selectedColor: AppColors.primary.withOpacity(0.2),
      checkmarkColor: AppColors.primary,
    );
  }

  void _showFilterDialog(String label, String key) {
    List<String> options = [];
    
    switch (key) {
      case 'weight_class':
        options = AppConstants.weightClasses;
        break;
      case 'level':
        options = AppConstants.levels;
        break;
      case 'location_code':
        options = ['SEOUL', 'BUSAN', 'DAEGU', 'INCHEON', 'GWANGJU'];
        break;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select $label'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: options.length,
            itemBuilder: (context, index) {
              final option = options[index];
              return ListTile(
                title: Text(option.replaceAll('_', ' ').toUpperCase()),
                onTap: () {
                  _updateFilter(key, option);
                  Navigator.of(context).pop();
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileAvatars() {
    // Mock profile avatars - in a real app, this would show recent users
    final mockUsers = [
      {'name': 'J. Smith', 'avatar': 'J'},
      {'name': 'A. Smith', 'avatar': 'A'},
      {'name': 'M. Johnson', 'avatar': 'M'},
      {'name': 'R. Williams', 'avatar': 'R'},
    ];

    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
        itemCount: mockUsers.length,
        itemBuilder: (context, index) {
          final user = mockUsers[index];
          return Padding(
            padding: const EdgeInsets.only(right: AppSizes.md),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: Text(
                    user['avatar']!,
                    style: AppTextStyles.body1.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.xs),
                Text(
                  user['name']!,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
