import 'package:flutter/material.dart';

class TimeUtils {
  // Convert minutes from midnight to TimeOfDay
  static TimeOfDay minutesToTimeOfDay(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return TimeOfDay(hour: hours, minute: mins);
  }

  // Convert TimeOfDay to minutes from midnight
  static int timeOfDayToMinutes(TimeOfDay time) {
    return time.hour * 60 + time.minute;
  }

  // Format minutes to HH:MM string
  static String formatMinutes(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    return '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}';
  }

  // Format TimeOfDay to string
  static String formatTimeOfDay(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  // Get date without time
  static DateTime getDateOnly(DateTime dateTime) {
    return DateTime(dateTime.year, dateTime.month, dateTime.day);
  }

  // Get the start of the day (00:00) for a given date
  static DateTime getWakingDayStart(DateTime moment, int WakingStartMinures) {
    final todayWakingStart = DateTime(
      moment.year,
      moment.month,
      moment.day,
    ).add(Duration(minutes: WakingStartMinures));
    if (moment.isBefore(todayWakingStart)) {
      // If the current moment is before today's waking start, return yesterday's waking start
      return DateTime(
        moment.year,
        moment.month,
        moment.day,
      ).subtract(const Duration(days: 1));
    } else {
      // Otherwise, return today's waking start
      return DateTime(moment.year, moment.month, moment.day);
    }
  }

  static DateTime getSlabDate(DateTime slabTime, int wakingStartMinutes) {
    return getWakingDayStart(slabTime, wakingStartMinutes);
  }

  static Map<String, DateTime> getWakingDayRange(
    DateTime wakingDayStart,
    int wakingStartMinutes,
    int wakingEndMinutes,
  ) {
    final wakingStart = wakingDayStart.add(
      Duration(minutes: wakingStartMinutes),
    );
    final wakingEnd = wakingDayStart.add(Duration(minutes: wakingEndMinutes));
    final effectiveWakingEnd = wakingEndMinutes < wakingStartMinutes
        ? wakingEnd.add(const Duration(days: 1))
        : wakingEnd;
    return {'start': wakingStart, 'end': effectiveWakingEnd};
  }

  static int getCurrentSlabNumber(
    DateTime currentTime,
    int wakingStartMinutes,
    int wakingEndMinutes,
    int slabDurationMinutes,
  ) {
    final wakingDayStart = getWakingDayStart(currentTime, wakingStartMinutes);
    final wakingStart = wakingDayStart.add(
      Duration(minutes: wakingStartMinutes),
    );

    // Calculate effective waking end (handle overnight schedules)
    final wakingEnd = wakingDayStart.add(Duration(minutes: wakingEndMinutes));
    final effectiveWakingEnd = wakingEndMinutes < wakingStartMinutes
        ? wakingEnd.add(const Duration(days: 1))
        : wakingEnd;

    final minutesElapsed = currentTime.difference(wakingStart).inMinutes;

    // If before waking start, return 0
    if (minutesElapsed < 0) {
      return 0;
    }

    // If past waking end, return the total number of slabs for the day
    if (currentTime.isAfter(effectiveWakingEnd)) {
      return getTotalSlabsInDay(
        wakingStartMinutes,
        wakingEndMinutes,
        slabDurationMinutes,
      );
    }

    return (minutesElapsed ~/ slabDurationMinutes) + 1;
  }

  static int getTotalSlabsInDay(
    int wakingStartMinutes,
    int WakingEndMinutes,
    int slabDurationMinutes,
  ) {
    int totalMinutes;
    if (WakingEndMinutes < wakingStartMinutes) {
      // If the waking end time is on the next day, calculate total minutes accordingly
      totalMinutes =
          (1440 - wakingStartMinutes) +
          WakingEndMinutes; // 1440 minutes in a day
    } else {
      totalMinutes = WakingEndMinutes - wakingStartMinutes;
    }
    return totalMinutes ~/ slabDurationMinutes;
  }

  static Map<String, DateTime> getSlabTimeRange(
    int slabNumber,
    DateTime wakingDayStart,
    int WakingStartMinutes,
    int slabDurationMinutes,
  ) {
    final wakingStart = wakingDayStart.add(
      Duration(minutes: WakingStartMinutes),
    );
    final slabStart = wakingStart.add(
      Duration(minutes: (slabNumber - 1) * slabDurationMinutes),
    );
    final slabEnd = slabStart.add(Duration(minutes: slabDurationMinutes));
    return {'start': slabStart, 'end': slabEnd};
  }
}
