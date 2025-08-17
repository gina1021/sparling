import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/posts_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/post_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Load posts when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PostsProvider>(context, listen: false).loadPosts();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _navigateToCreatePost() {
    Navigator.of(context).pushNamed('/create-post');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Sparring'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _navigateToCreatePost,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(text: 'Local Boxers'),
            Tab(text: 'Recommended'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLocalBoxersTab(),
          _buildRecommendedTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'home_fab',
        onPressed: _navigateToCreatePost,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textLight,
        icon: const Icon(Icons.add),
        label: const Text('Find sparring'),
      ),
    );
  }

  Widget _buildLocalBoxersTab() {
    return Consumer<PostsProvider>(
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
                  'No sparring posts yet',
                  style: AppTextStyles.headline4.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSizes.sm),
                Text(
                  'Be the first to create a sparring post!',
                  style: AppTextStyles.body2,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSizes.lg),
                ElevatedButton(
                  onPressed: _navigateToCreatePost,
                  child: const Text('Create Post'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => postsProvider.loadPosts(),
          child: ListView.builder(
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
    );
  }

  Widget _buildRecommendedTab() {
    // For now, show the same posts but with different filters
    // In a real app, this would show recommended posts based on user preferences
    return Consumer<PostsProvider>(
      builder: (context, postsProvider, child) {
        if (postsProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          );
        }

        // Filter posts for recommendations (example: show posts from advanced users)
        final recommendedPosts = postsProvider.posts
            .where((post) => post.level == 'advanced' || post.level == 'expert')
            .toList();

        if (recommendedPosts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.recommend,
                  size: 64,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: AppSizes.md),
                Text(
                  'No recommendations yet',
                  style: AppTextStyles.headline4.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSizes.sm),
                Text(
                  'We\'ll show you recommended sparring partners here!',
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
            padding: const EdgeInsets.all(AppSizes.md),
            itemCount: recommendedPosts.length,
            itemBuilder: (context, index) {
              final post = recommendedPosts[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSizes.md),
                child: PostCard(post: post),
              );
            },
          ),
        );
      },
    );
  }
}
