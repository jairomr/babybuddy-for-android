import 'dart:typed_data';
import 'package:flutter/material.dart';

class ChildAvatar extends StatelessWidget {
  const ChildAvatar({super.key, required this.name, this.photo});
  final String name;
  final Future<Uint8List?>? photo;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Widget fallback() => Center(
      child: Text(
        name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase(),
        style: TextStyle(
          color: colors.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    return Semantics(
      label: name,
      image: true,
      child: ExcludeSemantics(
        child: ClipOval(
          child: SizedBox.square(
            dimension: 48,
            child: ColoredBox(
              color: colors.primaryContainer,
              child: FutureBuilder<Uint8List?>(
                key: ValueKey(photo),
                future: photo,
                builder: (context, snapshot) {
                  final bytes = snapshot.data;
                  if (bytes == null || bytes.isEmpty) return fallback();
                  return Image.memory(
                    bytes,
                    fit: BoxFit.cover,
                    cacheWidth: 192,
                    errorBuilder: (_, error, stack) => fallback(),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
