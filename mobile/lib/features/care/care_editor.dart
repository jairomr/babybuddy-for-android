import 'package:flutter/material.dart';
import '../../core/care_icon.dart';
import '../../l10n/app_localizations.dart';
import 'care_store.dart';
import 'labels.dart';
import 'amount_scale.dart';
import '../../core/network/api_error_message.dart';

class CareEditor extends StatefulWidget {
  const CareEditor({super.key, required this.store, required this.kind});
  final CareStore store;
  final CareKind kind;
  @override
  State<CareEditor> createState() => _CareEditorState();
}

class _CareEditorState extends State<CareEditor> {
  late final CareDraft draft = widget.store.draft(widget.kind);
  bool saving = false;
  String? error;
  final formKey = GlobalKey<FormState>();
  late final amountController = TextEditingController(text: draft.amount);
  @override
  void dispose() {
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
    final hasAmount = kind == CareKind.feeding || kind == CareKind.pumping;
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
                CareIcon(kind),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    careLabel(l, kind),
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
                                  }),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l.feedingMethod,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children:
                              (draft.food == null
                                      ? <FeedingMethod>[]
                                      : CareStore.methodsFor(draft.food!))
                                  .map(
                                    (method) => ChoiceChip(
                                      avatar: CareIcon(
                                        CareKind.feeding,
                                        asset: methodAsset(method),
                                        size: 23,
                                      ),
                                      label: Text(methodLabel(l, method)),
                                      selected: draft.method == method,
                                      onSelected: (_) =>
                                          setState(() => draft.method = method),
                                    ),
                                  )
                                  .toList(),
                        ),
                        const SizedBox(height: 20),
                      ],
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
                            (draft.food == null || draft.method == null))
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        setState(() {
                          saving = true;
                          error = null;
                        });
                        try {
                          await widget.store.save(kind);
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
