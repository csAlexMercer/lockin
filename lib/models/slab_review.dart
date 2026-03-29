import 'package:isar/isar.dart';

part 'slab_review.g.dart';

@collection
class SlabReview {
  Id id = Isar.autoIncrement;

  @Index()
  late DateTime slabStartTime;

  late DateTime slabEndTime;

  late int slabNumber; // 1, 2, 3, ..., N

  late String comment;

  late int productivityScore; // -5 to 5

  @Index()
  late DateTime dateDay; // Date without time for querying by day

  // Helper to get date string
  String get dateDayString {
    return '${dateDay.year}-${dateDay.month.toString().padLeft(2, '0')}-${dateDay.day.toString().padLeft(2, '0')}';
  }
}