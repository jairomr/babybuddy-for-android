"""Write gallery routing glue from the reviewed catalog and generated classes."""
import json,re
from pathlib import Path
root=Path(__file__).parent
screens=json.loads((root/'screens.json').read_text())
lines=["import 'package:flutter/material.dart';", "import 'generated/penpot/penpot.dart' as p;",'', 'typedef ScreenFactory = Widget Function(ValueChanged<p.PenpotPrototypeInteraction> onAction);','', 'final screenFactories = <String, ScreenFactory>{']
for s in screens:
 key=s['id'];path=root/'gallery/lib/generated/penpot/components'/('screen_'+key+'.dart')
 source=path.read_text();name=re.search(r'class (\w+) extends',source).group(1)
 args='onPrototypeInteraction: onAction' if 'this.onPrototypeInteraction' in source else ''
 lines.append(f"  '{key}': (onAction) => p.{name}({args}),")
lines += ['};','','const screenTitles = <String, String>{']
lines += [f'  {json.dumps(s["id"])}: {json.dumps(s["title"],ensure_ascii=False)},' for s in screens]
lines += ['};','','const destinationRoutes = <p.PenpotDestination, String>{']
enums=(root/'gallery/lib/generated/penpot/prototype_destinations.dart').read_text().split('enum PenpotPrototypeAction')[0]
for s in screens:
 suffix='Screen'+''.join(x[0].upper()+x[1:] for x in s['id'].split('_'))
 name='babyBuddyScreens'+suffix
 if name in enums:lines.append(f"  p.PenpotDestination.{name}: '{s['id']}',")
lines+=['};','']
(root/'gallery/lib/screen_registry.dart').write_text('\n'.join(lines))
