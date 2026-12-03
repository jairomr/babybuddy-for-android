import 'package:flutter/material.dart';
import '../features/care/care_store.dart';
import '../features/health/health_kind.dart';

class CareIcon extends StatelessWidget {
  const CareIcon(
    this.kind, {
    super.key,
    this.size = 28,
    this.color,
    this.asset,
    this.resource,
  });
  final CareKind kind;
  final double size;
  final Color? color;
  final String? asset;
  final String? resource;
  static const paths = {
    CareKind.feeding: 'assets/icons/breast.png',
    CareKind.sleep: 'assets/legacy_icons/sleep.png',
    CareKind.tummyTime: 'assets/legacy_icons/crawl.png',
    CareKind.pumping: 'assets/legacy_icons/pumping.png',
    CareKind.diaper: 'assets/legacy_icons/diaper.png',
    CareKind.note: 'assets/legacy_icons/notes.png',
  };
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: HealthKind.fromResource(resource) != null
        ? Icon(
            HealthKind.fromResource(resource)!.icon,
            size: size,
            color: color,
          )
        : resource == 'baths'
        ? Icon(Icons.bathtub_outlined, size: size, color: color)
        : kind == CareKind.medication && asset == null
        ? Icon(Icons.medication_outlined, size: size, color: color)
        : Image.asset(
            asset ?? paths[kind]!,
            width: size,
            height: size,
            color: color ?? Theme.of(context).colorScheme.onSurface,
            filterQuality: FilterQuality.high,
          ),
  );
}
