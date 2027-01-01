import pathlib
for f in ['SCRStandalone60SagaHW','SCRStandalone60SagaDiag','SCRStandalone60SagaSim','SCRStandalone60SagaSimDiag']:
    p=pathlib.Path('scr-rebuild/standalone')/f
    b=p.read_bytes()
    hits={s:b.find(s.encode()) for s in ['WAIT','WARM','RUN TOT=','P95=','MISS=','V=','SAGA']}
    print(f,len(b),hits)
