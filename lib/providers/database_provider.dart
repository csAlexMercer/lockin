import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user_settings.dart';
import '../models/slab_review.dart';

final isarProvider = FutureProvider<Isar>((ref) async {
  final dir = await getApplicationDocumentsDirectory();

  return await Isar.open(
    [UserSettingsSchema, SlabReviewSchema],
    directory: dir.path,
  );
});