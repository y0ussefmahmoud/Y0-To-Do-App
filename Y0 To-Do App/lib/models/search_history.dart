// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:hive/hive.dart';

part 'search_history.g.dart';

/// Historical search query record entity.
///
/// Stores previous search terms along with timestamps and result counts.
@HiveType(typeId: 3)
class SearchHistory extends HiveObject {
  /// Unique search history entry identifier.
  @HiveField(0)
  final String id;
  
  /// Search query term text.
  @HiveField(1)
  final String query;
  
  /// Timestamp of search execution.
  @HiveField(2)
  final DateTime timestamp;
  
  /// Number of matching task results at time of search.
  @HiveField(3)
  final int resultCount;

  SearchHistory({
    required this.id,
    required this.query,
    required this.timestamp,
    required this.resultCount,
  });

  /// Creates a copy of this SearchHistory with optional updated fields.
  SearchHistory copyWith({
    String? id,
    String? query,
    DateTime? timestamp,
    int? resultCount,
  }) {
    return SearchHistory(
      id: id ?? this.id,
      query: query ?? this.query,
      timestamp: timestamp ?? this.timestamp,
      resultCount: resultCount ?? this.resultCount,
    );
  }

  @override
  String toString() {
    return 'SearchHistory(id: $id, query: $query, timestamp: $timestamp, resultCount: $resultCount)';
  }

  /// Serializes SearchHistory to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'query': query,
      'timestamp': timestamp.toIso8601String(),
      'resultCount': resultCount,
    };
  }

  /// Deserializes SearchHistory from a JSON map.
  factory SearchHistory.fromJson(Map<String, dynamic> json) {
    return SearchHistory(
      id: json['id'] as String,
      query: json['query'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      resultCount: json['resultCount'] as int,
    );
  }
}
