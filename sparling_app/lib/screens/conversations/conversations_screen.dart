import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/conversations_provider.dart';
import '../../utils/constants.dart';
import 'chat_screen.dart';

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  @override
  void initState() {
    super.initState();
    // Load conversations when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ConversationsProvider>(context, listen: false).loadConversations();
    });
  }

  void _createNewConversation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Conversation'),
        content: TextField(
          decoration: const InputDecoration(
            labelText: 'Conversation Title',
            hintText: 'Enter a title for your conversation',
          ),
          onSubmitted: (title) {
            Navigator.of(context).pop();
            _createConversation(title);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final textField = context.findRenderObject() as RenderBox?;
              if (textField != null) {
                final title = (textField as dynamic).text;
                Navigator.of(context).pop();
                _createConversation(title);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  Future<void> _createConversation(String title) async {
    final conversationsProvider = Provider.of<ConversationsProvider>(context, listen: false);
    final conversation = await conversationsProvider.createConversation(title: title);
    
    if (conversation != null && mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ChatScreen(conversation: conversation),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Conversations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _createNewConversation,
          ),
        ],
      ),
      body: Consumer<ConversationsProvider>(
        builder: (context, conversationsProvider, child) {
          if (conversationsProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            );
          }

          if (conversationsProvider.error != null) {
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
                    'Failed to load conversations',
                    style: AppTextStyles.headline4.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                  const SizedBox(height: AppSizes.sm),
                  Text(
                    conversationsProvider.error!,
                    style: AppTextStyles.body2,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSizes.lg),
                  ElevatedButton(
                    onPressed: () {
                      conversationsProvider.loadConversations();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (conversationsProvider.conversations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 64,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: AppSizes.md),
                  Text(
                    'No conversations yet',
                    style: AppTextStyles.headline4.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSizes.sm),
                  Text(
                    'Start a conversation to connect with other boxers!',
                    style: AppTextStyles.body2,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSizes.lg),
                  ElevatedButton(
                    onPressed: _createNewConversation,
                    child: const Text('Start Conversation'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => conversationsProvider.loadConversations(),
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSizes.md),
              itemCount: conversationsProvider.conversations.length,
              itemBuilder: (context, index) {
                final conversation = conversationsProvider.conversations[index];
                return _buildConversationTile(conversation);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'conversations_fab',
        onPressed: _createNewConversation,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textLight,
        child: const Icon(Icons.chat),
      ),
    );
  }

  Widget _buildConversationTile(conversation) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: Icon(
            Icons.chat,
            color: AppColors.primary,
          ),
        ),
        title: Text(
          conversation.title ?? 'New Conversation',
          style: AppTextStyles.body1.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          '${conversation.messageCount} messages',
          style: AppTextStyles.caption,
        ),
        trailing: conversation.updatedAt != null
            ? Text(
                _formatTime(conversation.updatedAt!),
                style: AppTextStyles.caption,
              )
            : null,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ChatScreen(conversation: conversation),
            ),
          );
        },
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
