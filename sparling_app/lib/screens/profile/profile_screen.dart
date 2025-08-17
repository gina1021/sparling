import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/posts_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/post_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    
    // Load user's posts when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PostsProvider>(context, listen: false).loadPosts();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _editProfile() {
    Navigator.of(context).pushNamed('/edit-profile');
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Provider.of<AuthProvider>(context, listen: false).logout();
              Navigator.of(context).pushReplacementNamed('/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.user;
        
        if (user == null) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(user.username),
            actions: [
              IconButton(
                icon: const Icon(Icons.more_vert),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (context) => _buildOptionsSheet(),
                  );
                },
              ),
            ],
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              tabs: const [
                Tab(text: 'Matches'),
                Tab(text: 'Highlights'),
                Tab(text: 'Favorites'),
              ],
            ),
          ),
          body: Column(
            children: [
              // Profile header
              _buildProfileHeader(user),
              
              // Tab content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildMatchesTab(),
                    _buildHighlightsTab(),
                    _buildFavoritesTab(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileHeader(user) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      child: Column(
        children: [
          // Profile picture
          CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: Text(
              user.username.substring(0, 1).toUpperCase(),
              style: AppTextStyles.headline1.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          
          const SizedBox(height: AppSizes.md),
          
          // User info
          Text(
            user.username,
            style: AppTextStyles.headline3,
          ),
          if (user.locationCode != null) ...[
            const SizedBox(height: AppSizes.xs),
            Text(
              user.locationCode!,
              style: AppTextStyles.body2,
            ),
          ],
          
          const SizedBox(height: AppSizes.lg),
          
          // Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem('45', 'Sparring'),
              _buildStatItem('78', 'Followers'),
              _buildStatItem('150', 'Following'),
            ],
          ),
          
          const SizedBox(height: AppSizes.lg),
          
          // Edit profile button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _editProfile,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
              ),
              child: const Text('Edit Profile'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.headline3.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }

  Widget _buildOptionsSheet() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('Edit Profile'),
            onTap: () {
              Navigator.of(context).pop();
              _editProfile();
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.of(context).pop();
              // TODO: Navigate to settings
            },
          ),
          ListTile(
            leading: const Icon(Icons.help),
            title: const Text('Help & Support'),
            onTap: () {
              Navigator.of(context).pop();
              // TODO: Navigate to help
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text('Logout', style: TextStyle(color: AppColors.error)),
            onTap: () {
              Navigator.of(context).pop();
              _logout();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMatchesTab() {
    return Consumer<PostsProvider>(
      builder: (context, postsProvider, child) {
        if (postsProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          );
        }

        // Filter posts for matches (example: posts with same weight class)
        final user = Provider.of<AuthProvider>(context, listen: false).user;
        final matches = postsProvider.posts
            .where((post) => 
                post.weightClass == user?.weightClass ||
                post.level == user?.level)
            .toList();

        if (matches.isEmpty) {
          return _buildEmptyState('No matches yet', 'Start sparring to see your matches here!');
        }

        return RefreshIndicator(
          onRefresh: () => postsProvider.loadPosts(),
          child: ListView.builder(
            padding: const EdgeInsets.all(AppSizes.md),
            itemCount: matches.length,
            itemBuilder: (context, index) {
              final post = matches[index];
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

  Widget _buildHighlightsTab() {
    return Consumer<PostsProvider>(
      builder: (context, postsProvider, child) {
        if (postsProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          );
        }

        // Filter posts for highlights (example: posts with high engagement)
        final highlights = postsProvider.posts
            .where((post) => post.level == 'advanced' || post.level == 'expert')
            .toList();

        if (highlights.isEmpty) {
          return _buildEmptyState('No highlights yet', 'Your best sparring moments will appear here!');
        }

        return RefreshIndicator(
          onRefresh: () => postsProvider.loadPosts(),
          child: ListView.builder(
            padding: const EdgeInsets.all(AppSizes.md),
            itemCount: highlights.length,
            itemBuilder: (context, index) {
              final post = highlights[index];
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

  Widget _buildFavoritesTab() {
    return Consumer<PostsProvider>(
      builder: (context, postsProvider, child) {
        if (postsProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          );
        }

        // Filter posts for favorites (example: posts from liked users)
        final favorites = postsProvider.posts
            .where((post) => post.user?.level == 'expert')
            .toList();

        if (favorites.isEmpty) {
          return _buildEmptyState('No favorites yet', 'Posts you like will appear here!');
        }

        return RefreshIndicator(
          onRefresh: () => postsProvider.loadPosts(),
          child: ListView.builder(
            padding: const EdgeInsets.all(AppSizes.md),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final post = favorites[index];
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

  Widget _buildEmptyState(String title, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.favorite_border,
            size: 64,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppSizes.md),
          Text(
            title,
            style: AppTextStyles.headline4.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSizes.sm),
          Text(
            message,
            style: AppTextStyles.body2,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
