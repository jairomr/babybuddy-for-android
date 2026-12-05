import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';
import '../care/care_store.dart';
import 'feeding_options.dart';

class FoodPortionsEditor extends StatefulWidget {
  const FoodPortionsEditor({
    super.key,
    required this.portions,
    required this.options,
    required this.onChanged,
  });
  final List<FoodPortion> portions;
  final FeedingOptions options;
  final VoidCallback onChanged;
  @override
  State<FoodPortionsEditor> createState() => _FoodPortionsEditorState();
}

class _FoodPortionsEditorState extends State<FoodPortionsEditor> {
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  bool selected(String name) =>
      widget.portions.any((p) => foodSearchKey(p.name) == foodSearchKey(name));
  void add(String name) {
    name = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.isEmpty ||
        name.length > 120 ||
        selected(name) ||
        widget.portions.length >= 50) {
      return;
    }
    setState(() {
      widget.portions.add(FoodPortion(name, unit: widget.options.portionUnit));
      search.clear();
    });
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final query = foodSearchKey(search.text);
    final matches = widget.options.foods
        .where((name) => foodSearchKey(name).contains(query) && !selected(name))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.foodCatalog, style: Theme.of(context).textTheme.titleMedium),
        Text(l.foodCatalogHint),
        Wrap(
          runSpacing: 8,
          spacing: 8,
          children: widget.options.quickFoods
              .where((n) => !selected(n))
              .take(5)
              .map(
                (name) =>
                    ActionChip(label: Text(name), onPressed: () => add(name)),
              )
              .toList(),
        ),
        TextField(
          controller: search,
          maxLength: 120,
          decoration: InputDecoration(
            labelText: l.searchFoods,
            suffixIcon: IconButton(
              tooltip: l.addFood,
              icon: const Icon(Icons.add),
              onPressed:
                  query.isEmpty ||
                      selected(search.text) ||
                      widget.portions.length >= 50
                  ? null
                  : () => add(search.text),
            ),
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: add,
        ),
        if (query.isNotEmpty && matches.isNotEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 180),
            child: ListView(
              shrinkWrap: true,
              children: matches
                  .map(
                    (name) =>
                        ListTile(title: Text(name), onTap: () => add(name)),
                  )
                  .toList(),
            ),
          ),
        for (final portion in widget.portions)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            key: ObjectKey(portion),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          portion.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: l.removeFood,
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          setState(() => widget.portions.remove(portion));
                          widget.onChanged();
                        },
                      ),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: portion.amount,
                          decoration: InputDecoration(
                            labelText: l.foodQuantity,
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (v) {
                            portion.amount = v;
                            widget.onChanged();
                          },
                          validator: (v) {
                            try {
                              CareStore.parseAmount(v ?? '');
                              return null;
                            } on FormatException {
                              return l.invalidAmount;
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue:
                              widget.options.units.containsKey(portion.unit)
                              ? portion.unit
                              : null,
                          decoration: InputDecoration(labelText: l.feedingUnit),
                          items: widget.options.units.entries
                              .map(
                                (u) => DropdownMenuItem(
                                  value: u.key,
                                  child: Text(u.value),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              portion.unit = v;
                              widget.onChanged();
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(l.foodRating),
                  ),
                  Wrap(
                    runSpacing: 8,
                    spacing: 4,
                    children: [
                      for (var i = 1; i <= 5; i++)
                        ChoiceChip(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('$i'),
                              const SizedBox(width: 2),
                              const Icon(Icons.star, size: 14),
                            ],
                          ),
                          selected: portion.rating == i,
                          onSelected: (_) {
                            setState(
                              () => portion.rating = portion.rating == i
                                  ? null
                                  : i,
                            );
                            widget.onChanged();
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}
