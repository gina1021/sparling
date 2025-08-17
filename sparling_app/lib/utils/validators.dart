class Validators {
  // Username validation
  static String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return 'Username is required';
    }
    
    if (value.length < 3) {
      return 'Username must be at least 3 characters long';
    }
    
    if (value.length > 80) {
      return 'Username must be less than 80 characters';
    }
    
    return null;
  }

  // Password validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (value.length < 6) {
      return 'Password must be at least 6 characters long';
    }
    
    return null;
  }

  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }

  // Height validation
  static String? validateHeight(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Height is optional
    }
    
    final height = double.tryParse(value);
    if (height == null) {
      return 'Please enter a valid height';
    }
    
    if (height <= 0 || height > 300) {
      return 'Height must be between 0 and 300 cm';
    }
    
    return null;
  }

  // Weight class validation
  static String? validateWeightClass(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Weight class is optional
    }
    
    final validWeightClasses = [
      'strawweight',
      'flyweight',
      'bantamweight',
      'featherweight',
      'lightweight',
      'welterweight',
      'middleweight',
      'light_heavyweight',
      'heavyweight',
      'super_heavyweight',
    ];
    
    if (!validWeightClasses.contains(value.toLowerCase())) {
      return 'Please select a valid weight class';
    }
    
    return null;
  }

  // Level validation
  static String? validateLevel(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Level is optional
    }
    
    final validLevels = [
      'beginner',
      'intermediate',
      'advanced',
      'expert',
    ];
    
    if (!validLevels.contains(value.toLowerCase())) {
      return 'Please select a valid level';
    }
    
    return null;
  }

  // Sex validation
  static String? validateSex(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Sex is optional
    }
    
    final validSexes = [
      'male',
      'female',
      'other',
    ];
    
    if (!validSexes.contains(value.toLowerCase())) {
      return 'Please select a valid option';
    }
    
    return null;
  }

  // Post title validation
  static String? validatePostTitle(String? value) {
    if (value == null || value.isEmpty) {
      return 'Title is required';
    }
    
    if (value.length > 200) {
      return 'Title must be less than 200 characters';
    }
    
    return null;
  }

  // Post content validation
  static String? validatePostContent(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Content is optional
    }
    
    if (value.length > 1000) {
      return 'Content must be less than 1000 characters';
    }
    
    return null;
  }

  // Message content validation
  static String? validateMessageContent(String? value) {
    if (value == null || value.isEmpty) {
      return 'Message content is required';
    }
    
    if (value.length > 500) {
      return 'Message must be less than 500 characters';
    }
    
    return null;
  }

  // Location code validation
  static String? validateLocationCode(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Location code is optional
    }
    
    if (value.length > 10) {
      return 'Location code must be less than 10 characters';
    }
    
    return null;
  }

  // Description validation
  static String? validateDescription(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Description is optional
    }
    
    if (value.length > 500) {
      return 'Description must be less than 500 characters';
    }
    
    return null;
  }

  // Duration validation
  static String? validateDuration(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Duration is optional
    }
    
    final duration = int.tryParse(value);
    if (duration == null) {
      return 'Please enter a valid duration';
    }
    
    if (duration <= 0) {
      return 'Duration must be greater than 0';
    }
    
    return null;
  }

  // Partner name validation
  static String? validatePartnerName(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Partner name is optional
    }
    
    if (value.length > 100) {
      return 'Partner name must be less than 100 characters';
    }
    
    return null;
  }

  // Combined validation for registration
  static Map<String, String?> validateRegistration({
    required String username,
    required String password,
    String? email,
    String? weightClass,
    String? height,
    String? sex,
    String? level,
    String? locationCode,
    String? description,
  }) {
    return {
      'username': validateUsername(username),
      'password': validatePassword(password),
      'email': email != null ? validateEmail(email) : null,
      'weightClass': validateWeightClass(weightClass),
      'height': validateHeight(height),
      'sex': validateSex(sex),
      'level': validateLevel(level),
      'locationCode': validateLocationCode(locationCode),
      'description': validateDescription(description),
    };
  }

  // Combined validation for post creation
  static Map<String, String?> validatePostCreation({
    required String title,
    String? content,
    String? weightClass,
    String? level,
    String? sex,
    String? height,
    String? locationCode,
  }) {
    return {
      'title': validatePostTitle(title),
      'content': validatePostContent(content),
      'weightClass': validateWeightClass(weightClass),
      'level': validateLevel(level),
      'sex': validateSex(sex),
      'height': validateHeight(height?.toString()),
      'locationCode': validateLocationCode(locationCode),
    };
  }

  // Check if any validation errors exist
  static bool hasErrors(Map<String, String?> validations) {
    return validations.values.any((error) => error != null);
  }

  // Get first error message
  static String? getFirstError(Map<String, String?> validations) {
    for (final error in validations.values) {
      if (error != null) {
        return error;
      }
    }
    return null;
  }
}
