import '../care/api_care_store.dart';
import '../care/care_store.dart';

class TreatmentStore {
  TreatmentStore(this.care);
  final ApiCareStore care;
  List<Map<String, dynamic>> items = [];
  bool canAdd = false;

  Future<void> load() async {
    final data = await care.api.request('treatments/?child_id=${care.childId}');
    items = (data['items'] as List).cast<Map<String, dynamic>>();
    canAdd = data['can_add'] == true;
  }

  Future<void> activate(Map<String, dynamic> item) async {
    await care.api.request(
      'treatments/${item['id']}/activation/',
      json: {
        'active': item['active'] != true,
        'expected_signature': item['signature'],
      },
    );
    await care.reload();
    await load();
    // Surface notification sync failures: saved state is not delivery evidence.
    if (care.reminders.error != null) throw care.reminders.error!;
  }

  ScheduledDose dose(Map<String, dynamic> item) => ScheduledDose(
    id: 'manual:${item['id']}',
    childId: care.childId,
    scheduledAt: care.serverNow,
    title: item['name'] as String,
    detail: item['detail'] as String,
    treatmentId: item['id'] as int,
    signature: item['signature'] as String,
    canConfirm: item['can_record'] == true,
    unscheduled: true,
  );
}
