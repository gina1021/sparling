class Conversation {
  final int id;
  final int userId;
  final String? title;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isActive;
  final int messageCount;

  Conversation({
    required this.id,
    required this.userId,
    this.title,
    this.createdAt,
    this.updatedAt,
    this.isActive = true,
    this.messageCount = 0,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : null,
      isActive: json['is_active'] ?? true,
      messageCount: json['message_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_active': isActive,
      'message_count': messageCount,
    };
  }

  Conversation copyWith({
    int? id,
    int? userId,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    int? messageCount,
  }) {
    return Conversation(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      messageCount: messageCount ?? this.messageCount,
    );
  }

  @override
  String toString() {
    return 'Conversation(id: $id, title: $title, messageCount: $messageCount)';
  }
}

class Message {
  final int id;
  final int conversationId;
  final String content;
  final String role; // 'user' or 'assistant'
  final DateTime? createdAt;
  final int? tokensUsed;

  Message({
    required this.id,
    required this.conversationId,
    required this.content,
    required this.role,
    this.createdAt,
    this.tokensUsed,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      conversationId: json['conversation_id'],
      content: json['content'],
      role: json['role'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
      tokensUsed: json['tokens_used'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversation_id': conversationId,
      'content': content,
      'role': role,
      'created_at': createdAt?.toIso8601String(),
      'tokens_used': tokensUsed,
    };
  }

  Message copyWith({
    int? id,
    int? conversationId,
    String? content,
    String? role,
    DateTime? createdAt,
    int? tokensUsed,
  }) {
    return Message(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      content: content ?? this.content,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      tokensUsed: tokensUsed ?? this.tokensUsed,
    );
  }

  @override
  String toString() {
    return 'Message(id: $id, role: $role, content: ${content.substring(0, content.length > 20 ? 20 : content.length)}...)';
  }
}
