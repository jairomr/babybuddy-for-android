"""Attach checkout references to the editable Penpot boards through the MCP helper."""
import json
import logging
import sys
from pathlib import Path

root = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(root / 'artifacts/penpot'))
from mcp_client import request

logging.basicConfig(level=logging.INFO, format='%(levelname)s %(message)s')
screens = json.loads(Path(__file__).with_name('screens.json').read_text())
references = {}
for entry in screens:
    source = entry.get('source')
    if source and (root / source).is_file():
        source = (root / source).resolve().relative_to(root).as_posix()
    else:
        source = None
    references[entry['id']] = {'source': source, 'classification': entry['classification']}

result = request('tools/call', {'name': 'execute_code', 'arguments': {'code': '''
const D=storage.design;
if(penpot.currentPage.id!==D.pageId)throw Error('Página de design incorreta');
const refs=''' + json.dumps(references) + ''';
let linked=0, proposed=0;
for(const [key, reference] of Object.entries(refs)){
  const board=D.boards[key];
  if(!board)throw Error('Tela ausente: '+key);
  board.setPluginData('appSource',reference.source ?? '');
  board.setPluginData('designClassification',reference.classification);
  if(reference.source)linked++;
  else proposed++;
}
return {linked,withoutSource:proposed};
'''}})
response = json.loads(result['result']['content'][0]['text'])
logging.info('Penpot source references: %s', response['result'])
