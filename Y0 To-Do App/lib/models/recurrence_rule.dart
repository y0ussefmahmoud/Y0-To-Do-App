// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:hive/hive.dart';

part 'recurrence_rule.g.dart';

/// Recurrence frequency patterns supported by the recurrence engine.
@HiveType(typeId: 9)
enum RecurrenceFrequency {
  @HiveField(0)
  daily,

  @HiveField(1)
  weekly,

  @HiveField(2)
  monthly,

  @HiveField(3)
  custom,
}

/// Task recurring schedule configuration rule entity.
@HiveType(typeId: 5)
class RecurrenceRule {
  /// Recurrence cycle frequency (daily, weekly, monthly, custom).
  @HiveField(0)
  final RecurrenceFrequency frequency;

  /// Recurrence interval multiplier (e.g., every 1 day, every 2 weeks).
  @HiveField(1)
  final int interval;

  /// Optional weekdays for weekly/custom recurring tasks (1 = Monday ... 7 = Sunday).
  @HiveField(2)
  final List<int>? daysOfWeek;

  /// Optional termination date after which the recurrence ceases.
  @HiveField(3)
  final DateTime? endDate;

  const RecurrenceRule({
    required this.frequency,
    this.interval = 1,
    this.daysOfWeek,
    this.endDate,
  });

  /// Calculates the next occurrence date based on the current due date.
  /// Returns null if the calculated date exceeds [endDate].
  DateTime? calculateNextDueDate(DateTime fromDate) {
    DateTime nextDate;

    switch (frequency) {
      case RecurrenceFrequency.daily:
        nextDate = fromDate.add(Duration(days: interval > 0 ? interval : 1));
        break;

      case RecurrenceFrequency.weekly:
        if (daysOfWeek != null && daysOfWeek!.isNotEmpty) {
          final sortedDays = List<int>.from(daysOfWeek!)..sort();
          final currentWeekday = fromDate.weekday;
          int? nextDay;

          for (final day in sortedDays) {
            if (day > currentWeekday) {
              nextDay = day;
              break;
            }
          }

          if (nextDay != null) {
            final daysToAdd = nextDay - currentWeekday;
            nextDate = fromDate.add(Duration(days: daysToAdd));
          } else {
            // Roll over into the following week
            final daysToNextWeekFirstDay =
                (7 - currentWeekday) + sortedDays.first + ((interval - 1) * 7);
            nextDate = fromDate.add(Duration(days: daysToNextWeekFirstDay));
          }
        } else {
          nextDate = fromDate.add(Duration(days: 7 * (interval > 0 ? interval : 1)));
        }
        break;

      case RecurrenceFrequency.monthly:
        final currentMonth = fromDate.month;
        final currentYear = fromDate.year;
        final monthsToAdd = interval > 0 ? interval : 1;

        int newMonth = currentMonth + monthsToAdd;
        int newYear = currentYear;

        while (newMonth > 12) {
          newMonth -= 12;
          newYear += 1;
        }

        // Clamp to last valid day of month (e.g. Feb 28/29, April 30)
        final lastDayOfNewMonth = DateTime(newYear, newMonth + 1, 0).day;
        final newDay = fromDate.day <= lastDayOfNewMonth ? fromDate.day : lastDayOfNewMonth;

        nextDate = DateTime(
          newYear,
          newMonth,
          newDay,
          fromDate.hour,
          fromDate.minute,
          fromDate.second,
        );
        break;

      case RecurrenceFrequency.custom:
        nextDate = fromDate.add(Duration(days: interval > 0 ? interval : 1));
        break;
    }

    // Verify boundary against recurrence end date
    if (endDate != null && nextDate.isAfter(endDate!)) {
      return null;
    }

    return nextDate;
  }

  /// English descriptive label fallback.
  String get label {
    switch (frequency) {
      case RecurrenceFrequency.daily:
        return interval > 1 ? 'Every $interval days' : 'Daily';
      case RecurrenceFrequency.weekly:
        return interval > 1 ? 'Every $interval weeks' : 'Weekly';
      case RecurrenceFrequency.monthly:
        return interval > 1 ? 'Every $interval months' : 'Monthly';
      case RecurrenceFrequency.custom:
        return 'Custom';
    }
  }

  /// Creates a copy of this RecurrenceRule with optional updated fields.
  RecurrenceRule copyWith({
    RecurrenceFrequency? frequency,
    int? interval,
    List<int>? daysOfWeek,
    DateTime? endDate,
  }) {
    return RecurrenceRule(
      frequency: frequency ?? this.frequency,
      interval: interval ?? this.interval,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      endDate: endDate ?? this.endDate,
    );
  }

  /// Serializes RecurrenceRule to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'frequency': frequency.name,
      'interval': interval,
      'daysOfWeek': daysOfWeek,
      'endDate': endDate?.toIso8601String(),
    };
  }

  /// Deserializes RecurrenceRule from a JSON map.
  factory RecurrenceRule.fromJson(Map<String, dynamic> json) {
    return RecurrenceRule(
      frequency: RecurrenceFrequency.values.firstWhere(
        (e) => e.name == json['frequency'],
        orElse: () => RecurrenceFrequency.daily,
      ),
      interval: json['interval'] as int? ?? 1,
      daysOfWeek: (json['daysOfWeek'] as List<dynamic>?)?.map((e) => e as int).toList(),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate'] as String) : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecurrenceRule &&
          runtimeType == other.runtimeType &&
          frequency == other.frequency &&
          interval == other.interval &&
          endDate == other.endDate;

  @override
  int get hashCode => frequency.hashCode ^ interval.hashCode ^ endDate.hashCode;
}
