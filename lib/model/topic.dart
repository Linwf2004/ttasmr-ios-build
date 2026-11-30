/// 对应 package:ttasmr/model/topic.dart（Ttopic / CategoryTopicData）。
class Topic {
  int? topicId;
  String? topicName;
  String? topicKeyword;
  String? cover;
  int? topicCount;
  int? topicTotal;
  String? description;

  Topic({
    this.topicId,
    this.topicName,
    this.topicKeyword,
    this.cover,
    this.topicCount,
    this.topicTotal,
    this.description,
  });

  factory Topic.fromJson(Map<String, dynamic> json) => Topic(
        topicId: json['topic_id'] is num ? (json['topic_id'] as num).toInt() : null,
        topicName: json['topic_name']?.toString(),
        topicKeyword: json['topic_keyword']?.toString(),
        cover: json['cover']?.toString(),
        topicCount: json['topic_count'] is num ? (json['topic_count'] as num).toInt() : null,
        topicTotal: json['topic_total'] is num ? (json['topic_total'] as num).toInt() : null,
        description: json['description']?.toString(),
      );
}

class Category {
  int? categoryId;
  String? categoryName;
  String? categoryKeyword;
  String? cover;
  int? count;

  Category({
    this.categoryId,
    this.categoryName,
    this.categoryKeyword,
    this.cover,
    this.count,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        categoryId: json['category_id'] is num ? (json['category_id'] as num).toInt() : null,
        categoryName: json['category_name']?.toString(),
        categoryKeyword: json['category_keyword']?.toString(),
        cover: json['cover']?.toString(),
        count: json['count'] is num ? (json['count'] as num).toInt() : null,
      );
}

/// 对应 package:ttasmr/model/category_data.dart。
class CategoryData {
  List<Category> categories;
  List<Topic> topics;
  String? title;

  CategoryData({this.categories = const [], this.topics = const [], this.title});

  factory CategoryData.fromJson(Map<String, dynamic> json) {
    List<T> parse<T>(String key, T Function(Map<String, dynamic>) f) {
      final raw = json[key];
      if (raw is! List) return <T>[];
      return raw
          .whereType<Map>()
          .map((e) => f(Map<String, dynamic>.from(e)))
          .toList();
    }

    return CategoryData(
      title: json['category_name']?.toString(),
      categories: parse('categories', Category.fromJson),
      topics: parse('topics', Topic.fromJson),
    );
  }
}
