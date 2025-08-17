import 'package:flutter/material.dart';
import '../models/post.dart';
import '../utils/constants.dart';

class PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback? onTap;
  final VoidCallback? onLike;
  final VoidCallback? onComment;
  final VoidCallback? onShare;

  const PostCard({
    super.key,
    required this.post,
    this.onTap,
    this.onLike,
    this.onComment,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User info header
              Row(
                children: [
                  // User avatar
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Text(
                      post.user?.username.substring(0, 1).toUpperCase() ?? 'U',
                      style: AppTextStyles.body1.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  
                  // User details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.user?.username ?? 'Unknown User',
                          style: AppTextStyles.body1.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (post.locationCode != null)
                          Text(
                            post.locationCode!,
                            style: AppTextStyles.caption,
                          ),
                      ],
                    ),
                  ),
                  
                  // Time
                  Text(
                    _formatTime(post.time),
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
              
              const SizedBox(height: AppSizes.md),
              
              // Post content
              if (post.title.isNotEmpty)
                Text(
                  post.title,
                  style: AppTextStyles.headline4,
                ),
              
              if (post.content != null && post.content!.isNotEmpty) ...[
                const SizedBox(height: AppSizes.sm),
                Text(
                  post.content!,
                  style: AppTextStyles.body1,
                ),
              ],
              
              const SizedBox(height: AppSizes.md),
              
              // Post metadata
              Wrap(
                spacing: AppSizes.sm,
                runSpacing: AppSizes.xs,
                children: [
                  if (post.weightClass != null)
                    _buildChip(
                      icon: Icons.fitness_center,
                      label: post.weightClass!.replaceAll('_', ' ').toUpperCase(),
                    ),
                  if (post.level != null)
                    _buildChip(
                      icon: Icons.star,
                      label: post.level!.toUpperCase(),
                    ),
                  if (post.sex != null)
                    _buildChip(
                      icon: Icons.person,
                      label: post.sex!.toUpperCase(),
                    ),
                  if (post.height != null)
                    _buildChip(
                      icon: Icons.height,
                      label: '${post.height!.toStringAsFixed(0)}cm',
                    ),
                ],
              ),
              
              const SizedBox(height: AppSizes.md),
              
              // Action buttons
              Row(
                children: [
                  // Like button
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.favorite_border,
                      label: 'Like',
                      onPressed: onLike,
                    ),
                  ),
                  
                  const SizedBox(width: AppSizes.sm),
                  
                  // Comment button
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.comment_outlined,
                      label: 'Comment',
                      onPressed: onComment,
                    ),
                  ),
                  
                  const SizedBox(width: AppSizes.sm),
                  
                  // Share button
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.share_outlined,
                      label: 'Share',
                      onPressed: onShare,
                    ),
                  ),
                  
                  const SizedBox(width: AppSizes.sm),
                  
                  // Contact button
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // TODO: Navigate to chat or contact user
                      },
                      icon: const Icon(Icons.message, size: 14),
                      label: const Text('Contact'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textLight,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.sm,
                          vertical: AppSizes.xs,
                        ),
                        textStyle: AppTextStyles.caption.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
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

  Widget _buildChip({
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sm,
        vertical: AppSizes.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSizes.xs),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    VoidCallback? onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.xs,
          vertical: AppSizes.xs,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
                fontSize: 10,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
