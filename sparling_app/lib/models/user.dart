class User {
  final int id;
  final String username;
  final String? weightClass;
  final double? height;
  final String? sex;
  final String? locationCode;
  final String? level;
  final String? description;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isActive;

  User({
    required this.id,
    required this.username,
    this.weightClass,
    this.height,
    this.sex,
    this.locationCode,
    this.level,
    this.description,
    this.createdAt,
    this.updatedAt,
    this.isActive = true,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      username: json['username'] as String,
      weightClass: json['weight_class'] as String?,
      height: json['height'] != null ? (json['height'] is int ? (json['height'] as int).toDouble() : json['height'] as double) : null,
      sex: json['sex'] as String?,
      locationCode: json['location_code'] as String?,
      level: json['level'] as String?,
      description: json['description'] as String?,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String) 
          : null,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'weight_class': weightClass,
      'height': height,
      'sex': sex,
      'location_code': locationCode,
      'level': level,
      'description': description,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_active': isActive,
    };
  }

  User copyWith({
    int? id,
    String? username,
    String? weightClass,
    double? height,
    String? sex,
    String? locationCode,
    String? level,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      weightClass: weightClass ?? this.weightClass,
      height: height ?? this.height,
      sex: sex ?? this.sex,
      locationCode: locationCode ?? this.locationCode,
      level: level ?? this.level,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, username: $username, level: $level, weightClass: $weightClass)';
  }
}
