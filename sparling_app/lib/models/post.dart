import 'user.dart';

class Post {
  final int id;
  final String title;
  final String? content;
  final int userId;
  final String? locationCode;
  final DateTime time;
  final String? weightClass;
  final String? level;
  final String? sex;
  final double? height;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isActive;
  final User? user;

  Post({
    required this.id,
    required this.title,
    this.content,
    required this.userId,
    this.locationCode,
    required this.time,
    this.weightClass,
    this.level,
    this.sex,
    this.height,
    this.createdAt,
    this.updatedAt,
    this.isActive = true,
    this.user,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'] as int,
      title: json['title'] as String,
      content: json['content'] as String?,
      userId: json['user_id'] as int,
      locationCode: json['location_code'] as String?,
      time: DateTime.parse(json['time'] as String),
      weightClass: json['weight_class'] as String?,
      level: json['level'] as String?,
      sex: json['sex'] as String?,
      height: json['height'] != null ? (json['height'] is int ? (json['height'] as int).toDouble() : json['height'] as double) : null,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String) 
          : null,
      isActive: json['is_active'] as bool? ?? true,
      user: json['user'] != null ? User.fromJson(json['user'] as Map<String, dynamic>) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'user_id': userId,
      'location_code': locationCode,
      'time': time.toIso8601String(),
      'weight_class': weightClass,
      'level': level,
      'sex': sex,
      'height': height,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_active': isActive,
      'user': user?.toJson(),
    };
  }

  Post copyWith({
    int? id,
    String? title,
    String? content,
    int? userId,
    String? locationCode,
    DateTime? time,
    String? weightClass,
    String? level,
    String? sex,
    double? height,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    User? user,
  }) {
    return Post(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      userId: userId ?? this.userId,
      locationCode: locationCode ?? this.locationCode,
      time: time ?? this.time,
      weightClass: weightClass ?? this.weightClass,
      level: level ?? this.level,
      sex: sex ?? this.sex,
      height: height ?? this.height,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      user: user ?? this.user,
    );
  }

  @override
  String toString() {
    return 'Post(id: $id, title: $title, userId: $userId, level: $level)';
  }
}
