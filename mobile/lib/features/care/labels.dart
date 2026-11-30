import '../../l10n/app_localizations.dart';
import 'care_store.dart';

String careLabel(AppLocalizations l, CareKind kind) => switch (kind) {
  CareKind.feeding => l.feeding,
  CareKind.sleep => l.sleep,
  CareKind.tummyTime => l.tummyTime,
  CareKind.pumping => l.pumping,
  CareKind.diaper => l.diaper,
  CareKind.note => l.note,
  CareKind.medication => l.medications,
};
String foodLabel(AppLocalizations l, Food value) => switch (value) {
  Food.breastMilk => l.breastMilk,
  Food.formula => l.formula,
  Food.fortifiedMilk => l.fortifiedMilk,
  Food.solidFood => l.solidFood,
};
String methodLabel(AppLocalizations l, FeedingMethod value) => switch (value) {
  FeedingMethod.left => l.leftBreast,
  FeedingMethod.right => l.rightBreast,
  FeedingMethod.both => l.bothBreasts,
  FeedingMethod.bottle => l.bottle,
  FeedingMethod.parentFed => l.parentFed,
  FeedingMethod.selfFed => l.selfFed,
};
String methodAsset(FeedingMethod value) => switch (value) {
  FeedingMethod.left => 'assets/icons/breast_left.png',
  FeedingMethod.right => 'assets/icons/breast_right.png',
  FeedingMethod.both => 'assets/icons/breast.png',
  FeedingMethod.bottle => 'assets/legacy_icons/bottle.png',
  FeedingMethod.parentFed ||
  FeedingMethod.selfFed => 'assets/legacy_icons/solid_food.png',
};
String elapsed(DateTime start, DateTime now) {
  final seconds = now.difference(start).inSeconds.clamp(0, 8640000);
  return '${(seconds ~/ 3600).toString().padLeft(2, '0')}:'
      '${(seconds ~/ 60 % 60).toString().padLeft(2, '0')}:'
      '${(seconds % 60).toString().padLeft(2, '0')}';
}
