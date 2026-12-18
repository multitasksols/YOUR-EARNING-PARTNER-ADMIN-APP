class UserModel {
  final String id;
  final String username;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String avatarUrl;
  final List<String> role;
  final String accountStatus;
  final bool isVerified;
  final bool isActive;

  UserModel({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.avatarUrl,
    required this.role,
    required this.accountStatus,
    required this.isVerified,
    required this.isActive,
  });

  String get fullName {
    final name = '$firstName $lastName'.trim();
    if (name.isNotEmpty) return name;
    if (username.isNotEmpty) return username;
    if (email.isNotEmpty) return email.split('@').first;
    return 'Admin';
  }

  String get initials {
    if (firstName.isNotEmpty && lastName.isNotEmpty) {
      return '${firstName[0]}${lastName[0]}'.toUpperCase();
    } else if (fullName.isNotEmpty && fullName.length >= 2) {
      final parts = fullName.split(RegExp(r'\s+'));
      if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      }
      return fullName.substring(0, 2).toUpperCase();
    } else if (username.isNotEmpty && username.length >= 2) {
      return username.substring(0, 2).toUpperCase();
    }
    return 'AD';
  }

  String get roleFormatted {
    if (role.isEmpty) return 'Administrator';
    final primary = role.first.toLowerCase();
    if (primary.contains('super')) return 'Super Administrator';
    if (primary.contains('admin')) return 'Administrator';
    if (primary.contains('manager')) return 'Operations Manager';
    if (primary.contains('editor')) return 'Content Editor';
    if (primary.contains('support')) return 'Support Desk';
    return primary.toUpperCase();
  }

  bool get hasAvatar => avatarUrl.trim().isNotEmpty;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // 1. Extract avatar with extensive fallbacks for Cloudinary objects and various keys
    dynamic rawAvatar = json['avatar'] ??
        json['profilePicture'] ??
        json['profilePic'] ??
        json['profileImage'] ??
        json['image'] ??
        json['photo'] ??
        json['avatarUrl'] ??
        json['imageUrl'];

    if (rawAvatar == null && json['admin'] is Map) {
      final admin = json['admin'] as Map;
      rawAvatar = admin['avatar'] ?? admin['profilePicture'] ?? admin['image'];
    }

    String parsedAvatar = '';
    if (rawAvatar is String) {
      parsedAvatar = rawAvatar.trim();
    } else if (rawAvatar is Map) {
      parsedAvatar = (rawAvatar['url'] ??
              rawAvatar['secure_url'] ??
              rawAvatar['path'] ??
              rawAvatar['src'] ??
              '')
          .toString()
          .trim();
    }

    // Normalize relative backend URLs to absolute API URLs
    if (parsedAvatar.isNotEmpty) {
      if (parsedAvatar.startsWith('data:')) {
        // Base64 data URI
      } else if (!parsedAvatar.startsWith('http://') &&
          !parsedAvatar.startsWith('https://')) {
        final cleanPath = parsedAvatar.replaceFirst(RegExp(r'^/+'), '');
        parsedAvatar = 'https://api.yourearningpartner.com/$cleanPath';
      }
    }

    // 2. Extract names
    final fName = (json['firstname'] ??
            json['firstName'] ??
            json['name'] ??
            json['first_name'] ??
            '')
        .toString()
        .trim();
    final lName = (json['lastname'] ??
            json['lastName'] ??
            json['last_name'] ??
            '')
        .toString()
        .trim();
    final uName = (json['username'] ??
            json['userName'] ??
            json['user_name'] ??
            (fName.isNotEmpty ? fName : 'Admin'))
        .toString()
        .trim();

    // 3. Extract roles
    List<String> rolesList = [];
    final roleData = json['role'] ?? json['roles'];
    if (roleData is List) {
      rolesList = roleData.map((e) => e.toString()).toList();
    } else if (roleData is String && roleData.isNotEmpty) {
      rolesList = [roleData];
    } else {
      rolesList = ['admin'];
    }

    return UserModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      username: uName,
      firstName: fName,
      lastName: lName,
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? json['phoneNumber'] ?? '').toString(),
      avatarUrl: parsedAvatar,
      role: rolesList,
      accountStatus: (json['accountStatus'] ?? json['status'] ?? 'active').toString(),
      isVerified: json['isVerified'] == true || json['verified'] == true,
      isActive: json['isActive'] == true || json['active'] != false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'username': username,
      'firstname': firstName,
      'lastname': lastName,
      'email': email,
      'phone': phone,
      'avatar': avatarUrl,
      'role': role,
      'accountStatus': accountStatus,
      'isVerified': isVerified,
      'isActive': isActive,
    };
  }

  UserModel copyWith({
    String? id,
    String? username,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? avatarUrl,
    List<String>? role,
    String? accountStatus,
    bool? isVerified,
    bool? isActive,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role ?? this.role,
      accountStatus: accountStatus ?? this.accountStatus,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
    );
  }
}
