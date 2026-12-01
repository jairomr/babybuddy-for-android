import '../feeding/feeding_options.dart';
import '../feeding/food_portions_editor.dart';
import 'package:flutter/material.dart';
import '../../core/care_icon.dart';
import '../../l10n/app_localizations.dart';
import 'care_store.dart';
import 'labels.dart';
import 'amount_scale.dart';
import '../../core/network/api_error_message.dart';

class CareEditor extends StatefulWidget {
  const CareEditor({
    super.key,
    required this.store,
    required this.kind,
    this.quickFood = false,
  });
  final CareStore store;
  final CareKind kind;
  final bool quickFood;
  @override
  State<CareEditor> createState() => _CareEditorState();
}

class _CareEditorState extends State<CareEditor> {
  late final CareDraft draft = widget.quickFood
      ? widget.store.foodDraft()
      : widget.store.draft(widget.kind);
  bool saving = false;
  FeedingOptions? options;
  bool loadingOptions = false;
  @override
  void initState() {
    super.initState();
    if (widget.kind == CareKind.feeding) loadOptions();
  }

  Future<void> loadOptions() async {
    setState(() {
      loadingOptions = true;
      error = null;
    });
    try {
      final loaded = await widget.store.feedingOptions();
      if (!mounted) return;
      setState(() {
        options = loaded;
        draft.amountUnit ??= loaded.defaultUnit;
      });
    } catch (e) {
      if (mounted) {
        setState(
          () => error = apiErrorMessage(e, AppLocalizations.of(context)!),
        );
      }
    } finally {
      if (mounted) setState(() => loadingOptions = false);
    }
  }

  List<FeedingMethod> get methods {
    if (draft.food == null) return [];
    if (options?.supported != true) return CareStore.methodsFor(draft.food!);
    return switch (draft.food!) {
      Food.breastMilk => [
        FeedingMethod.left,
        FeedingMethod.right,
        FeedingMethod.both,
      ],
      Food.solidFood => [FeedingMethod.parentFed, FeedingMethod.selfFed],
      _ => [FeedingMethod.bottle],
    };
  }

  void changed() {
    widget.store.persistDrafts();
  }

  String? error;
  final formKey = GlobalKey<FormState>();
  late final amountController = TextEditingController(text: draft.amount);
  @override
  void dispose() {
    changed();
    amountController.dispose();
    super.dispose();
  }

  void setAmount(double? value) {
    setState(() {
      draft.amount = value == null || !value.isFinite
          ? ''
          : value.toStringAsFixed(1);
      amountController.text = draft.amount;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final kind = widget.kind;
    final hasAmount =
        kind == CareKind.pumping ||
        (kind == CareKind.feeding &&
            !(options?.supported == true &&
                [Food.breastMilk, Food.solidFood].contains(draft.food)));
    final units = options == null
        ? <String>[]
        : [Food.formula, Food.fortifiedMilk].contains(draft.food)
        ? options!.volumeUnits
        : options!.units.keys.toList();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                CareIcon(
                  kind,
                  asset: widget.quickFood
                      ? 'assets/legacy_icons/solid_food.png'
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.quickFood ? l.solidFood : careLabel(l, kind),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  tooltip: l.close,
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (widget.store.isDemo)
              Text(l.demoOnly, style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 20),
            Flexible(
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (kind == CareKind.feeding) ...[
                        if (!widget.quickFood) ...[
                          Text(
                            l.feedingType,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: Food.values
                                .map(
                                  (food) => ChoiceChip(
                                    label: Text(foodLabel(l, food)),
                                    selected: draft.food == food,
                                    onSelected: (_) => setState(() {
                                      draft.food = food;
                                      draft.method = null;
                                      changed();
                                    }),
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 20),
                        ],
                        Text(
                          l.feedingMethod,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: methods
                              .map(
                                (method) => ChoiceChip(
                                  avatar: CareIcon(
                                    CareKind.feeding,
                                    asset: methodAsset(method),
                                    size: 23,
                                  ),
                                  label: Text(methodLabel(l, method)),
                                  selected: draft.method == method,
                                  onSelected: (_) => setState(() {
                                    draft.method = method;
                                    changed();
                                  }),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 20),
                        if (draft.method == FeedingMethod.both) ...[
                          Text(
                            l.lastBreast,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final side in ['left', 'right'])
                                ChoiceChip(
                                  key: ValueKey('last-breast-$side'),
                                  avatar: CareIcon(
                                    CareKind.feeding,
                                    asset: methodAsset(
                                      side == 'left'
                                          ? FeedingMethod.left
                                          : FeedingMethod.right,
                                    ),
                                    size: 23,
                                  ),
                                  label: Text(
                                    side == 'left'
                                        ? l.leftBreast
                                        : l.rightBreast,
                                  ),
                                  selected: draft.lastBreast == side,
                                  onSelected: (selected) => setState(() {
                                    draft.lastBreast = selected ? side : null;
                                    changed();
                                  }),
                                ),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                      ],
                      if (kind == CareKind.feeding && loadingOptions)
                        const LinearProgressIndicator(),
                      if (kind == CareKind.feeding &&
                          options == null &&
                          !loadingOptions)
                        TextButton(
                          onPressed: loadOptions,
                          child: Text(l.careRetry),
                        ),
                      if (kind == CareKind.feeding &&
                          draft.food == Food.solidFood &&
                          options?.supported == true)
                        FoodPortionsEditor(
                          portions: draft.portions,
                          options: options!,
                          onChanged: changed,
                        ),
                      if (hasAmount) ...[
                        Text(
                          l.amount,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Row(
                          children: [
                            IconButton(
                              tooltip: l.decreaseAmount,
                              onPressed: () {
                                final value =
                                    double.tryParse(
                                      draft.amount.replaceAll(',', '.'),
                                    ) ??
                                    0;
                                setAmount(
                                  value <= 0
                                      ? null
                                      : (value - 1).clamp(0, double.infinity),
                                );
                              },
                              icon: const Icon(Icons.remove),
                            ),
                            Expanded(
                              child: Slider(
                                min: -1,
                                max: 46,
                                value: AmountScale.position(
                                  double.tryParse(
                                    draft.amount.replaceAll(',', '.'),
                                  ),
                                ),
                                semanticFormatterCallback: (v) =>
                                    AmountScale.value(v)?.toString() ??
                                    l.noAmount,
                                onChanged: (v) =>
                                    setAmount(AmountScale.value(v)),
                              ),
                            ),
                            IconButton(
                              tooltip: l.increaseAmount,
                              onPressed: () {
                                final value = double.tryParse(
                                  draft.amount.replaceAll(',', '.'),
                                );
                                setAmount(value == null ? 0 : value + 1);
                              },
                              icon: const Icon(Icons.add),
                            ),
                          ],
                        ),
                        TextFormField(
                          controller: amountController,
                          decoration: InputDecoration(
                            labelText: l.amount,
                            hintText: l.amountHint,
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (v) => setState(() => draft.amount = v),
                          validator: (v) {
                            try {
                              CareStore.parseAmount(v ?? '');
                              return null;
                            } on FormatException {
                              return l.invalidAmount;
                            }
                          },
                        ),
                        if (kind == CareKind.feeding && units.isNotEmpty)
                          DropdownButtonFormField<String>(
                            key: ValueKey('feeding-unit-${draft.food}'),
                            initialValue: units.contains(draft.amountUnit)
                                ? draft.amountUnit
                                : null,
                            decoration: InputDecoration(
                              labelText: l.feedingUnit,
                            ),
                            items: units
                                .map(
                                  (u) => DropdownMenuItem(
                                    value: u,
                                    child: Text(options!.units[u]!),
                                  ),
                                )
                                .toList(),
                            validator: (v) =>
                                draft.amount.trim().isNotEmpty &&
                                    !units.contains(v)
                                ? l.chooseFeedingUnit
                                : null,
                            onChanged: (v) {
                              draft.amountUnit = v;
                              changed();
                            },
                          ),
                        TextButton(
                          onPressed: () => setAmount(null),
                          child: Text(l.noAmount),
                        ),
                        const SizedBox(height: 16),
                      ],
                      TextFormField(
                        initialValue: draft.notes,
                        maxLines: 3,
                        minLines: 2,
                        decoration: InputDecoration(labelText: l.notes),
                        onChanged: (v) => draft.notes = v,
                        validator: (v) =>
                            kind == CareKind.note && (v ?? '').trim().isEmpty
                            ? l.emptyNotes
                            : null,
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
            if (error != null)
              Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('save-care'),
                icon: const Icon(Icons.check_rounded),
                label: Text(l.save),
                onPressed:
                    saving ||
                        (kind == CareKind.feeding &&
                            (options == null ||
                                loadingOptions ||
                                draft.food == null ||
                                !methods.contains(draft.method)))
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        setState(() {
                          saving = true;
                          error = null;
                        });
                        try {
                          if (widget.quickFood) {
                            await widget.store.saveFood();
                          } else {
                            await widget.store.save(kind);
                          }
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                widget.store.isDemo
                                    ? l.saveDemo
                                    : l.savedOnServer,
                              ),
                            ),
                          );
                        } catch (e) {
                          if (mounted) {
                            setState(() => error = apiErrorMessage(e, l));
                          }
                        } finally {
                          if (mounted) setState(() => saving = false);
                        }
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
