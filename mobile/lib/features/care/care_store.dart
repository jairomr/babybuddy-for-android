import 'dart:async';
import '../feeding/feeding_options.dart';
import 'package:flutter/foundation.dart';

enum CareKind { feeding, sleep, tummyTime, pumping, diaper, note, medication }

enum Food { breastMilk, formula, fortifiedMilk, solidFood }

enum FeedingMethod { left, right, both, bottle, parentFed, selfFed }

class CareDraft {
  String? operationKey;
  DateTime? stoppedAt;
  DateTime? stoppedTimerStart;
  String notes = '';
  String tags = '';
  String amount = '';
  String? amountUnit;
  final List<FoodPortion> portions = [];
  Food? food;
  FeedingMethod? method;
  String? lastBreast;
  bool simultaneousPumping = false;
  String? pumpingSide;
  String? pumpingMethod;
  String pumpingAmountMl = '';
  bool get breastfeeding =>
      food == Food.breastMilk &&
      [
        FeedingMethod.left,
        FeedingMethod.right,
        FeedingMethod.both,
      ].contains(method);
  String color = '';
  bool wet = false;
  bool solid = false;
  bool rashCream = false;
  String rashSeverity = '';
}

class CareEntry {
  const CareEntry({
    required this.childId,
    required this.kind,
    required this.time,
    this.startedAt,
    this.notes = '',
    this.amount,
    this.food,
    this.method,
    this.lastBreast,
    this.color = '',
    this.details = const [],
    this.tags = const [],
    this.noteId,
    this.serverLabel,
    this.webRecordId,
    this.durationSeconds = 0,
    this.editPath,
    this.wet = false,
    this.solid = false,
    this.rashCream,
    this.resource,
    this.pending = false,
  });
  final String childId;
  final CareKind kind;
  final DateTime time;
  final DateTime? startedAt;
  final String notes;
  final double? amount;
  final Food? food;
  final FeedingMethod? method;
  final String? lastBreast;
  final String color;
  final List<String> details;
  final List<String> tags;
  final String? noteId;
  final String? serverLabel;
  final String? webRecordId, editPath;
  final int durationSeconds;
  final bool wet;
  final bool solid;
  final bool? rashCream;
  final String? resource;
  final bool pending;
}

class ScheduledDose {
  ScheduledDose({
    required this.id,
    required this.childId,
    required this.scheduledAt,
    this.title,
    this.detail,
    this.treatmentId,
    this.signature = '',
    this.canConfirm = true,
    this.takenAt,
    this.skippedAt,
    this.canSkip = false,
    this.asNeeded = false,
    this.unscheduled = false,
    this.pending = false,
  });
  final String id;
  final String childId;
  final DateTime scheduledAt;
  DateTime? takenAt;
  DateTime? skippedAt;
  bool pending;
  final bool canSkip;
  final bool asNeeded, unscheduled;
  bool get resolved => takenAt != null || skippedAt != null || pending;
  final String? title;
  final String? detail;
  final int? treatmentId;
  final String signature;
  final bool canConfirm;
}

abstract class CareStore extends ChangeNotifier {
  CareStore({DateTime Function()? clock}) : clock = clock ?? DateTime.now;
  final DateTime Function() clock;
  Map<String, String> get childNames;
  Future<Uint8List?>? childPhoto(String id) => null;
  DateTime? childBirthDate(String id) => null;
  bool get busy => false;
  bool get hasPendingWrites => false;
  String get serverAddress => '';
  Future<void> reload() async {}
  Future<List<Map>> diaperTags() async => [];
  Future<FeedingOptions> feedingOptions() async => const FeedingOptions(
    supported: true,
    units: {'ml': 'mL', 'l': 'L', 'g': 'g', 'kg': 'kg'},
    defaultUnit: 'ml',
  );
  Future<void> persistDrafts() async {}
  void clearDraft(CareKind kind) => _drafts.remove(_key(kind));
  String childId = '';
  final List<ScheduledDose> doses = [];
  final Map<String, CareDraft> _drafts = {};
  String _key(CareKind kind) => '$childId-${kind.name}';
  List<CareEntry> get entries;
  List<ScheduledDose> dosesForDays(int days);
  List<ScheduledDose> medicationForecast() {
    final now = clock();
    final until = now.add(const Duration(hours: 30));
    // Keep today's records and pending doses visible while extending the forecast.
    final todayIds = dosesForDays(1).map((dose) => dose.id).toSet();
    return doses
        .where(
          (dose) =>
              dose.childId == childId &&
              (todayIds.contains(dose.id) ||
                  (!dose.scheduledAt.isBefore(now) &&
                      dose.scheduledAt.isBefore(until))),
        )
        .toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
  }

  FutureOr<void> selectChild(String id);
  CareDraft draft(CareKind kind) =>
      _drafts.putIfAbsent(_key(kind), CareDraft.new);
  CareDraft foodDraft() => _drafts.putIfAbsent(
    '$childId-quick-food',
    () => CareDraft()..food = Food.solidFood,
  );
  void clearFoodDraft() => _drafts.remove('$childId-quick-food');
  DateTime? startedAt(CareKind kind);
  FutureOr<void> start(CareKind kind);
  void setDiaper({
    bool? wet,
    bool? solid,
    bool? rashCream,
    String? rashSeverity,
  }) {
    final value = draft(CareKind.diaper);
    if (wet != null) value.wet = wet;
    if (solid != null) value.solid = solid;
    if (rashCream != null) value.rashCream = rashCream;
    if (rashSeverity != null) value.rashSeverity = rashSeverity;
    notifyListeners();
  }

  static double? parseAmount(String value) {
    if (value.trim().isEmpty) return null;
    final amount = double.tryParse(value.trim().replaceAll(',', '.'));
    if (amount == null || !amount.isFinite || amount < 0) {
      throw const FormatException('Invalid amount');
    }
    return amount;
  }

  FutureOr<void> save(CareKind kind);
  FutureOr<void> saveFood();
  FutureOr<void> confirmDose(
    ScheduledDose dose, {
    DateTime? actualTime,
    bool allowEarly = false,
  });
  FutureOr<void> skipDose(ScheduledDose dose);
  static List<FeedingMethod> methodsFor(Food food) => food == Food.breastMilk
      ? FeedingMethod.values
      : [FeedingMethod.bottle, FeedingMethod.parentFed, FeedingMethod.selfFed];
}
