/// Values remain in the user's selected unit; Django performs canonical conversion.
class FoodPortion {
  FoodPortion(this.name, {this.amount = '', this.unit = 'g', this.rating});
  final String name;
  String amount;
  String unit;
  int? rating;
  Map<String, dynamic> toJson() => {
    'name': name,
    'amount': amount.replaceAll(',', '.'),
    'unit': unit,
    'rating': rating,
  };
  factory FoodPortion.fromJson(Map data) => FoodPortion(
    data['name'] as String,
    amount: '${data['amount'] ?? ''}',
    unit: data['unit'] as String? ?? 'g',
    rating: data['rating'] as int?,
  );
}

class FeedingOptions {
  const FeedingOptions({
    this.supported = false,
    this.units = const {},
    this.defaultUnit = '',
    this.foods = const [],
    this.quickFoods = const [],
    this.simultaneousPumping = false,
  });
  final bool supported;
  final bool simultaneousPumping;
  final Map<String, String> units;
  final String defaultUnit;
  final List<String> foods, quickFoods;
  factory FeedingOptions.fromForm(Map<String, dynamic> form) {
    final fields = (form['fields'] as List).cast<Map>();
    final food = fields.where((f) => f['name'] == 'food_entries').firstOrNull;
    final unit = fields.where((f) => f['name'] == 'amount_unit').firstOrNull;
    return FeedingOptions(
      simultaneousPumping: fields.any(
        (f) => f['name'] == 'simultaneous_pumping' && f['disabled'] != true,
      ),
      supported: food != null,
      units: {
        for (final o in (unit?['options'] as List? ?? []))
          if (o['value'] != '') o['value'] as String: o['label'] as String,
      },
      defaultUnit: unit?['value'] as String? ?? '',
      foods: [
        for (final s in (food?['suggestions'] as List? ?? []))
          s['name'] as String,
      ],
      quickFoods: (food?['quick_options'] as List? ?? []).cast<String>(),
    );
  }
  List<String> get volumeUnits =>
      units.keys.where((u) => ['ml', 'l', 'fl_oz'].contains(u)).toList();
  String get portionUnit => units.containsKey('g')
      ? 'g'
      : units.containsKey('oz')
      ? 'oz'
      : units.keys.firstOrNull ?? '';
}

String foodSearchKey(String text) {
  const accented = 'áàâãäåéèêëíìîïóòôõöúùûüçñ';
  const plain = 'aaaaaaeeeeiiiiooooouuuucn';
  final lower = text.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
  return lower
      .split('')
      .map((c) {
        final i = accented.indexOf(c);
        return i < 0 ? c : plain[i];
      })
      .join()
      .replaceAll(RegExp('[\u0300-\u036f]'), '');
}
