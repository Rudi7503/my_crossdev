import pathlib
import sys
if len(sys.argv) != 2:
    raise SystemExit("Pass the existing Markdown file as the only argument")
p = pathlib.Path(sys.argv[1])
note='''\n\n## Update Runde 14\n\n- Auf dem A6000 liegen jetzt der zentrierte Diagnose-Build\n  `SCRStandalone60SagaDiag` (475388 Byte, SHA-256\n  `3007FD8305158C1B6CE75F4FA66725EC114215887E63E50DD48B2FEA99352643`)\n  und die aktualisierte `README-a6000.txt` (11077 Byte, SHA-256\n  `96EAEDED2CAFF1AEA6659709A22E506AC82936379EE5FC2CC26412C8AC4F278E`).\n  Beide wurden per ACP rückgelesen und sind hashgeprüft.\n- Die Tabellenwerte oben für Diag/README (475380/9940) sind damit historisch.\n- Das Overlay liegt nun bei Ausgabezeilen 260..295 (Bildmitte) statt in den\n  oberen 36 Zeilen; ein neuer Lauf mit Sichtprüfung steht noch aus.\n'''
text=p.read_text(encoding='utf-8',errors='replace')
if note not in text:
    p.write_text(text+note,encoding='utf-8')
print('note present')
