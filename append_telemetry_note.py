import pathlib
import sys
if len(sys.argv) != 2:
    raise SystemExit("Pass the existing Markdown file as the only argument")
p = pathlib.Path(sys.argv[1])
note='''\n\n## Update Runde 14\n\nDer neue Diagnose-Build auf dem A6000 ist `SCRStandalone60SagaDiag`\n(475388 Byte, SHA-256 `3007FD83…52643`). Das 36-Zeilen-Overlay wird nicht\nmehr in den oberen 36 Ausgabezeilen, sondern bei den Ausgabezeilen 260..295\n(Bildmitte) gezeichnet, weil der obere Streifen am A6000-Monitor vermutlich\nim Overscan lag. Die Zählerbedeutung und das Format bleiben unverändert.\nDie Diag- und README-Dateien sind hochgeladen und per ACP-Rücklesen\nhashgeprüft; der neue Sichtlauf steht noch aus.\n'''
text=p.read_text(encoding='utf-8',errors='replace')
if note not in text:
    p.write_text(text+note,encoding='utf-8')
print('appended telemetry note')
