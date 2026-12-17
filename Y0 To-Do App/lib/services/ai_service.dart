// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'dart:math';
import '../models/task.dart';
import '../models/task_category.dart';

/// Natural Language Processing (NLP) and Artificial Intelligence service.
/// 
/// Provides local NLP task extraction and heuristic analysis:
/// - Priority extraction from text patterns (Arabic and English)
/// - Date and time parsing from natural phrases
/// - Task duration estimation
/// - Category recommendation
/// - Smart task suggestions based on time of day
/// - Productivity analytics
class AIService {
  static final AIService _instance = AIService._internal();
  
  factory AIService() => _instance;
  
  AIService._internal();

  /// In-memory cache for contextual suggestions indexed by hour (0-23).
  final Map<String, List<String>> _suggestionsCache = {};
  
  DateTime? _lastCacheTime;
  static const _cacheDuration = Duration(hours: 1);

  /// Performs NLP parsing on [text] to extract metadata and recommendations.
  TaskAnalysis analyzeTaskText(String text) {
    final analysis = TaskAnalysis();
    final lowerText = text.toLowerCase();
    
    analysis.priority = _extractPriority(lowerText);
    analysis.dueDate = _extractDate(lowerText);
    analysis.estimatedDuration = _estimateDuration(lowerText);
    analysis.suggestedCategory = _suggestCategory(lowerText);
    
    return analysis;
  }

  /// Extracts priority score (0: Low, 1: Medium, 2: High) from text patterns.
  int _extractPriority(String text) {
    final urgentWords = [
      'عاجل', 'مهم جداً', 'مهم جدا', 'مهم', 'ضروري', 'فوري', 'أسرع',
      'بسرعة', 'اسرع', 'حتمي', 'لا يتأخر',
      'urgent', 'important', 'critical', 'asap', 'immediately',
      'must', 'deadline', 'priority',
    ];
    final mediumWords = [
      'متوسط', 'عادي', 'اجتماع', 'meeting', 'مراجعة', 'review',
      'medium', 'normal', 'soon',
    ];
    final lowWords = [
      'بسيط', 'سهل', 'لاحقاً', 'لاحقا', 'مش مهم',
      'low', 'simple', 'easy', 'later', 'whenever',
    ];

    for (final word in urgentWords) {
      if (text.contains(word)) return 2;
    }

    for (final word in mediumWords) {
      if (text.contains(word)) return 1;
    }

    for (final word in lowWords) {
      if (text.contains(word)) return 0;
    }

    // Text length heuristic
    if (text.length > 50) return 1;

    return 0; // Default low priority
  }

  /// Extracts specific time from text.
  /// 
  /// Recognizes Arabic and English 12h/24h time expressions.
  ({int hour, int minute})? _extractTime(String text) {
    // English 12h patterns: "at 5pm", "at 5:30pm", "at 5 pm"
    final enTime12 = RegExp(
      r'at\s+(\d{1,2})(?::(\d{2}))?\s*(am|pm)',
      caseSensitive: false,
    );
    final en12Match = enTime12.firstMatch(text);
    if (en12Match != null) {
      int hour = int.parse(en12Match.group(1)!);
      final minute = int.tryParse(en12Match.group(2) ?? '0') ?? 0;
      final period = en12Match.group(3)!.toLowerCase();
      if (period == 'pm' && hour < 12) hour += 12;
      if (period == 'am' && hour == 12) hour = 0;
      return (hour: hour, minute: minute);
    }

    // English 24h patterns: "at 14:30", "at 9:00"
    final en24 = RegExp(r'at\s+(\d{1,2}):(\d{2})');
    final en24Match = en24.firstMatch(text);
    if (en24Match != null) {
      final hour = int.parse(en24Match.group(1)!);
      final minute = int.parse(en24Match.group(2)!);
      if (hour < 24 && minute < 60) return (hour: hour, minute: minute);
    }

    // English 24h hour-only pattern: "at 14", "at 9"
    final en24HourOnly = RegExp(r'at\s+(\d{1,2})(?![:\d])');
    final en24HourMatch = en24HourOnly.firstMatch(text);
    if (en24HourMatch != null) {
      final hour = int.parse(en24HourMatch.group(1)!);
      if (hour > 0 && hour < 24) return (hour: hour, minute: 0);
    }

    // Arabic patterns: "الساعة 5 مساءً", "الساعة 9:30 صباحاً"
    final arTime = RegExp(
      r'الساعة\s+(\d{1,2})(?::(\d{2}))?\s*(مساءً|مساء|صباحاً|صباح|ليلاً|ليل|ظهراً|ظهر)?',
    );
    final arMatch = arTime.firstMatch(text);
    if (arMatch != null) {
      int hour = int.parse(arMatch.group(1)!);
      final minute = int.tryParse(arMatch.group(2) ?? '0') ?? 0;
      final period = arMatch.group(3) ?? '';
      if ((period.contains('مساء') || period.contains('ليل')) && hour < 12) {
        hour += 12;
      }
      if (period.contains('ظهر') && hour < 12) hour = 12;
      if (hour < 24 && minute < 60) return (hour: hour, minute: minute);
    }

    return null;
  }

  /// Extracts date and merged time from input text.
  DateTime? _extractDate(String text) {
    final now = DateTime.now();
    DateTime? date;

    // Relative day patterns in Arabic and English
    if (text.contains('غداً') || text.contains('غدا') || text.contains('tomorrow')) {
      date = now.add(const Duration(days: 1));
    } else if (text.contains('بعد غد') || text.contains('day after tomorrow')) {
      date = now.add(const Duration(days: 2));
    } else if (text.contains('الأسبوع القادم') ||
        text.contains('الاسبوع القادم') ||
        text.contains('اسبوع القادم') ||
        text.contains('next week')) {
      date = now.add(const Duration(days: 7));
    } else if (text.contains('الشهر القادم') || text.contains('next month')) {
      date = DateTime(now.year, now.month + 1, now.day);
    } else if (text.contains('اليوم') || text.contains('today')) {
      date = now;
    } else {
      // Weekday names resolve to the next future occurrence of that day.
      final weekdayDate = _nextWeekdayOccurrence(text, now);
      if (weekdayDate != null) {
        date = weekdayDate;
      } else {
        // Regex for numeric dates DD/MM or DD-MM
        final dateRegex = RegExp(r'(\d{1,2})[\/\-](\d{1,2})');
        final match = dateRegex.firstMatch(text);
        if (match != null) {
          final day = int.parse(match.group(1)!);
          final month = int.parse(match.group(2)!);
          date = DateTime(now.year, month, day);
        }
      }
    }

    if (date == null) return null;

    // Merge extracted time if present
    final time = _extractTime(text);
    if (time != null) {
      return DateTime(date.year, date.month, date.day, time.hour, time.minute);
    }

    return DateTime(date.year, date.month, date.day);
  }

  /// Resolves Arabic and English weekday names to the next future occurrence.
  ///
  /// Returns `null` when [text] contains no weekday reference. When the named
  /// weekday is today, the occurrence rolls forward to next week so scheduled
  /// tasks always land in the future.
  DateTime? _nextWeekdayOccurrence(String text, DateTime now) {
    const arabicWeekdays = {
      'السبت': DateTime.saturday,
      'الأحد': DateTime.sunday,
      'الاحد': DateTime.sunday,
      'الاثنين': DateTime.monday,
      'الإثنين': DateTime.monday,
      'الثلاثاء': DateTime.tuesday,
      'الأربعاء': DateTime.wednesday,
      'الاربعاء': DateTime.wednesday,
      'الخميس': DateTime.thursday,
      'الجمعة': DateTime.friday,
    };
    const englishWeekdays = {
      'saturday': DateTime.saturday,
      'sunday': DateTime.sunday,
      'monday': DateTime.monday,
      'tuesday': DateTime.tuesday,
      'wednesday': DateTime.wednesday,
      'thursday': DateTime.thursday,
      'friday': DateTime.friday,
    };

    int? targetWeekday;
    for (final entry in arabicWeekdays.entries) {
      if (text.contains(entry.key)) {
        targetWeekday = entry.value;
        break;
      }
    }
    targetWeekday ??= englishWeekdays.entries
        .where((entry) => text.contains(entry.key))
        .map((entry) => entry.value)
        .firstOrNull;

    if (targetWeekday == null) return null;

    var daysAhead = (targetWeekday - now.weekday) % 7;
    if (daysAhead == 0) daysAhead = 7;
    return DateTime(now.year, now.month, now.day + daysAhead);
  }

  /// Estimates expected task duration in minutes.
  int _estimateDuration(String text) {
    final quickWords = ['سريع', 'بسيط', 'quick', 'simple', 'call', 'مكالمة'];
    final mediumWords = ['اجتماع', 'meeting', 'مراجعة', 'review', 'تقرير', 'report'];
    final longWords = ['مشروع', 'project', 'تطوير', 'development', 'دراسة', 'study'];
    
    for (String word in quickWords) {
      if (text.contains(word)) return 15;
    }
    
    for (String word in mediumWords) {
      if (text.contains(word)) return 60;
    }
    
    for (String word in longWords) {
      if (text.contains(word)) return 240;
    }
    
    if (text.length < 20) return 15;
    if (text.length < 50) return 30;
    return 60;
  }

  /// Suggests a category based on keyword analysis.
  String _suggestCategory(String text) {
    final workWords = ['عمل', 'مكتب', 'اجتماع', 'مشروع', 'تقرير', 'work', 'office', 'meeting', 'project', 'report'];
    final personalWords = ['شخصي', 'منزل', 'عائلة', 'تسوق', 'personal', 'home', 'family', 'shopping'];
    final studyWords = ['دراسة', 'تعلم', 'كتاب', 'قراءة', 'امتحان', 'study', 'learn', 'book', 'reading', 'exam'];
    final healthWords = ['رياضة', 'طبيب', 'صحة', 'تمرين', 'جيم', 'sport', 'doctor', 'health', 'exercise', 'gym'];
    
    for (String word in workWords) {
      if (text.contains(word)) return 'work';
    }
    
    for (String word in personalWords) {
      if (text.contains(word)) return 'personal';
    }
    
    for (String word in studyWords) {
      if (text.contains(word)) return 'study';
    }
    
    for (String word in healthWords) {
      if (text.contains(word)) return 'health';
    }
    
    return 'general';
  }

  /// Generates contextual smart task suggestions based on time of day.
  List<String> getSmartSuggestions(List<String> recentTasks) {
    final now = DateTime.now();
    final cacheKey = '${now.hour}';
    
    if (_isCacheValid() && _suggestionsCache.containsKey(cacheKey)) {
      return _suggestionsCache[cacheKey]!;
    }
    
    final suggestions = _generateSuggestions(now);
    _suggestionsCache[cacheKey] = suggestions;
    _lastCacheTime = now;
    
    return suggestions;
  }

  /// Generates heuristic suggestion list based on current hour and weekday.
  List<String> _generateSuggestions(DateTime now) {
    final suggestions = <String>[];
    final hour = now.hour;
    
    if (hour >= 6 && hour < 12) {
      suggestions.addAll([
        'مراجعة الإيميلات',
        'تحضير خطة اليوم',
        'ممارسة الرياضة',
      ]);
    } else if (hour >= 12 && hour < 17) {
      suggestions.addAll([
        'اجتماع فريق العمل',
        'مراجعة التقارير',
        'متابعة المشاريع',
      ]);
    } else {
      suggestions.addAll([
        'تحضير قائمة الغد',
        'قراءة كتاب',
        'وقت مع العائلة',
      ]);
    }
    
    final weekday = now.weekday;
    if (weekday == DateTime.monday) {
      suggestions.add('تخطيط الأسبوع');
    } else if (weekday == DateTime.friday) {
      suggestions.add('مراجعة إنجازات الأسبوع');
    }
    
    return suggestions.take(3).toList();
  }

  /// Validates the suggestion cache expiration.
  bool _isCacheValid() {
    if (_lastCacheTime == null) return false;
    final now = DateTime.now();
    return now.difference(_lastCacheTime!) < _cacheDuration;
  }

  /// Manually clears cached suggestions.
  void clearCache() {
    _suggestionsCache.clear();
    _lastCacheTime = null;
  }

  /// Analyzes productivity metrics from completed tasks history.
  ProductivityAnalysis analyzeProductivity(List<Map<String, dynamic>> completedTasks) {
    final analysis = ProductivityAnalysis();
    
    if (completedTasks.isEmpty) {
      analysis.score = 0;
      analysis.bestTimeToWork = 'Morning';
      analysis.suggestions = ['Start by adding your first tasks!'];
      return analysis;
    }
    
    final totalTasks = completedTasks.length;
    final now = DateTime.now();
    final completedToday = completedTasks.where((task) {
      final date = DateTime.parse(task['completedAt']);
      return date.year == now.year && date.month == now.month && date.day == now.day;
    }).length;
    
    analysis.score = ((completedToday / max(totalTasks * 0.1, 1)) * 100).clamp(0, 100).round();
    
    final hourCounts = <int, int>{};
    for (final task in completedTasks) {
      final hour = DateTime.parse(task['completedAt']).hour;
      hourCounts[hour] = (hourCounts[hour] ?? 0) + 1;
    }
    
    if (hourCounts.isNotEmpty) {
      final bestHour = hourCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
      if (bestHour >= 6 && bestHour < 12) {
        analysis.bestTimeToWork = 'Morning';
      } else if (bestHour >= 12 && bestHour < 17) {
        analysis.bestTimeToWork = 'Afternoon';
      } else {
        analysis.bestTimeToWork = 'Evening';
      }
    }
    
    analysis.suggestions = _generateImprovementSuggestions(analysis.score);
    
    return analysis;
  }

  /// Generates actionable improvement tips corresponding to productivity score.
  List<String> _generateImprovementSuggestions(int score) {
    if (score >= 80) {
      return [
        'Excellent work! Keep maintaining your pace.',
        'Challenge yourself with more complex tasks.',
        'Share your organization tips with teammates.',
      ];
    } else if (score >= 60) {
      return [
        'Good performance! Room for further efficiency.',
        'Break down larger tasks into smaller sub-tasks.',
        'Allocate designated focus blocks for each task.',
      ];
    } else if (score >= 40) {
      return [
        'Focus improvement needed.',
        'Start with easy tasks to build momentum.',
        'Try using the Pomodoro technique.',
      ];
    } else {
      return [
        'Start with small, manageable steps.',
        'Set realistic daily goals.',
        'Celebrate small accomplishments.',
      ];
    }
  }
  
  /// Generates smart search suggestions derived from existing tasks.
  Future<List<String>> generateSearchSuggestions(List<Task> tasks) async {
    final suggestions = <String>[];
    final now = DateTime.now();
    
    final categories = <String, int>{};
    final priorities = <int, int>{};
    final keywords = <String, int>{};
    
    for (final task in tasks) {
      categories[task.safeCategory.displayName] = (categories[task.safeCategory.displayName] ?? 0) + 1;
      priorities[task.priority] = (priorities[task.priority] ?? 0) + 1;
      
      final words = task.title.toLowerCase().split(' ');
      for (final word in words) {
        if (word.length > 3) {
          keywords[word] = (keywords[word] ?? 0) + 1;
        }
      }
    }
    
    suggestions.addAll([
      'Today Tasks',
      'Tomorrow Tasks',
      'This Week Tasks',
    ]);
    
    if (priorities[2] != null && priorities[2]! > 0) {
      suggestions.add('High Priority Tasks');
    }
    if (priorities[0] != null && priorities[0]! > 0) {
      suggestions.add('Low Priority Tasks');
    }
    
    final sortedCategories = categories.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    for (int i = 0; i < min(2, sortedCategories.length); i++) {
      suggestions.add('${sortedCategories[i].key} Tasks');
    }
    
    final overdueTasks = tasks.where((task) {
      if (task.dueDate != null) {
        return task.dueDate!.isBefore(now) && !task.isDone;
      }
      return false;
    }).length;
    
    if (overdueTasks > 0) {
      suggestions.add('Overdue Tasks');
    }
    
    final sortedKeywords = keywords.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    for (int i = 0; i < min(2, sortedKeywords.length); i++) {
      if (suggestions.length < 7) {
        suggestions.add(sortedKeywords[i].key);
      }
    }
    
    return suggestions.take(7).toList();
  }
  
  /// Ranks search results according to priority, due date, and string match score.
  Future<List<Task>> rankSearchResults(List<Task> tasks, String query) async {
    if (tasks.isEmpty) return tasks;
    
    final queryLower = query.toLowerCase();
    final now = DateTime.now();
    
    final scoredTasks = tasks.map((task) {
      double score = 0.0;
      
      // Priority weight (0-40)
      score += task.priority * 20;
      
      // Due date weight (0-30)
      if (task.dueDate != null) {
        final daysUntilDue = task.dueDate!.difference(now).inDays;
        if (daysUntilDue < 0) {
          score += 30; // Overdue tasks prioritized
        } else if (daysUntilDue == 0) {
          score += 25; // Due today
        } else if (daysUntilDue <= 3) {
          score += 20; // Due soon
        } else if (daysUntilDue <= 7) {
          score += 10; // Due this week
        }
      }
      
      // Match weight (0-30)
      final titleMatch = _calculateMatchScore(task.title.toLowerCase(), queryLower);
      final noteMatch = task.note != null 
          ? _calculateMatchScore(task.note!.toLowerCase(), queryLower)
          : 0.0;
      final categoryMatch = _calculateMatchScore(task.safeCategory.displayName.toLowerCase(), queryLower);
      
      score += (titleMatch * 0.6 + noteMatch * 0.3 + categoryMatch * 0.1) * 30;
      
      // Active tasks bonus
      if (!task.isDone) {
        score += 5;
      }
      
      return MapEntry(task, score);
    }).toList();
    
    scoredTasks.sort((a, b) => b.value.compareTo(a.value));
    
    return scoredTasks.map((entry) => entry.key).toList();
  }
  
  /// Computes string similarity score between target [text] and search [query] (0.0 to 1.0).
  double _calculateMatchScore(String text, String query) {
    if (query.isEmpty) return 0.0;
    if (text.isEmpty) return 0.0;
    
    if (text == query) return 1.0;
    if (text.contains(query)) return 0.8;
    
    final queryWords = query.split(' ');
    final textWords = text.split(' ');
    
    int matchedWords = 0;
    for (final qWord in queryWords) {
      for (final tWord in textWords) {
        if (tWord.contains(qWord)) {
          matchedWords++;
          break;
        }
      }
    }
    
    return matchedWords / queryWords.length;
  }
}

/// Results data model for NLP task text analysis.
class TaskAnalysis {
  /// Extracted priority level (0: Low, 1: Medium, 2: High).
  int priority = 0;
  
  /// Parsed scheduled due date and time.
  DateTime? dueDate;
  
  /// Estimated task duration in minutes.
  int estimatedDuration = 30;
  
  /// Recommended category identifier.
  String suggestedCategory = 'general';
}

/// Productivity insights and metrics data model.
class ProductivityAnalysis {
  /// Productivity rating score (0-100).
  int score = 0;
  
  /// Recommended time of day for focus work.
  String bestTimeToWork = 'Morning';
  
  /// Practical recommendations to improve workflow.
  List<String> suggestions = [];
}
