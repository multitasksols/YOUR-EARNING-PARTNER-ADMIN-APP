import 'package:flutter/material.dart';

enum BlogStatus {
  published,
  draft,
  archived;

  String get label {
    switch (this) {
      case BlogStatus.published:
        return 'Published';
      case BlogStatus.draft:
        return 'Draft';
      case BlogStatus.archived:
        return 'Archived';
    }
  }

  Color get color {
    switch (this) {
      case BlogStatus.published:
        return const Color(0xFF10B981);
      case BlogStatus.draft:
        return const Color(0xFFF59E0B);
      case BlogStatus.archived:
        return const Color(0xFF64748B);
    }
  }

  Color get bgColor {
    switch (this) {
      case BlogStatus.published:
        return const Color(0xFFECFDF5);
      case BlogStatus.draft:
        return const Color(0xFFFFFBEB);
      case BlogStatus.archived:
        return const Color(0xFFF1F5F9);
    }
  }
}

class BlogModel {
  final String id;
  final String title;
  final String excerpt;
  final String content;
  final String category;
  final String author;
  final BlogStatus status;
  final int viewsCount;
  final int readTimeMinutes;
  final DateTime publishedAt;
  final List<String> tags;
  final IconData icon;
  final Color iconColor;
  final bool isFeatured;

  const BlogModel({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.content,
    required this.category,
    required this.author,
    this.status = BlogStatus.published,
    this.viewsCount = 0,
    this.readTimeMinutes = 4,
    required this.publishedAt,
    this.tags = const [],
    this.icon = Icons.article_outlined,
    this.iconColor = const Color(0xFF2563EB),
    this.isFeatured = false,
  });

  String get formattedDate {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[publishedAt.month - 1]} ${publishedAt.day}, ${publishedAt.year}';
  }

  BlogModel copyWith({
    String? id,
    String? title,
    String? excerpt,
    String? content,
    String? category,
    String? author,
    BlogStatus? status,
    int? viewsCount,
    int? readTimeMinutes,
    DateTime? publishedAt,
    List<String>? tags,
    IconData? icon,
    Color? iconColor,
    bool? isFeatured,
  }) {
    return BlogModel(
      id: id ?? this.id,
      title: title ?? this.title,
      excerpt: excerpt ?? this.excerpt,
      content: content ?? this.content,
      category: category ?? this.category,
      author: author ?? this.author,
      status: status ?? this.status,
      viewsCount: viewsCount ?? this.viewsCount,
      readTimeMinutes: readTimeMinutes ?? this.readTimeMinutes,
      publishedAt: publishedAt ?? this.publishedAt,
      tags: tags ?? this.tags,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      isFeatured: isFeatured ?? this.isFeatured,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'excerpt': excerpt,
      'content': content,
      'category': category,
      'author': author,
      'status': status.name,
      'tags': tags,
      'isFeatured': isFeatured,
      // viewsCount, publishedAt are usually set by backend
    };
  }

  factory BlogModel.fromJson(Map<String, dynamic> json) {
    BlogStatus parsedStatus = BlogStatus.published;
    final statusStr = json['status']?.toString().toLowerCase();
    if (statusStr == 'draft') parsedStatus = BlogStatus.draft;
    if (statusStr == 'archived') parsedStatus = BlogStatus.archived;

    return BlogModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Untitled Blog',
      excerpt: json['excerpt']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      category: json['category']?.toString() ?? 'General',
      author: json['author']?.toString() ?? 'Admin',
      status: parsedStatus,
      viewsCount: json['viewsCount'] ?? json['views'] ?? 0,
      readTimeMinutes: json['readTimeMinutes'] ?? json['readTime'] ?? 4,
      publishedAt: json['publishedAt'] != null 
          ? DateTime.tryParse(json['publishedAt']) ?? DateTime.now() 
          : (json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) ?? DateTime.now() : DateTime.now()),
      tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? [],
      isFeatured: json['isFeatured'] ?? false,
      // Optional defaults for UI
      icon: Icons.article_outlined,
      iconColor: const Color(0xFF2563EB),
    );
  }
}
