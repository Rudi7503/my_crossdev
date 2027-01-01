import re,pathlib
root=pathlib.Path('scr-cleanroom/rebuild')
sites=[0x05DADE,0x05DB40,0x05DF30,0x061810,0x05DD6C,0x0602B8,0x0620AE,0x063CF2,0x063ED6,0x060764,0x0662DA,
0x05B4BE,0x061956,0x061972,0x06198E,0x0619C0,0x0619D8,0x0619F0,0x061AE2,0x061AFA,0x061B12,0x061B2C,0x061B44,0x061B5C,0x0639F8,0x063BE4,0x0640F2,0x06410A,0x064124,0x06413C,0x064156,0x06416E,
0x05DB9E,0x05DBAE,0x0611CE,0x05B366]
ranges=[]
for line in open(root/'functions.txt'):
    m=re.match(r'(\w+)\s+\$?([0-9A-Fa-f]+)\.\.\$?([0-9A-Fa-f]+)',line)
    if m: ranges.append((m.group(1),int(m.group(2),16),int(m.group(3),16)))
print('functions',len(ranges))
for s in sites:
    hits=[x for x in ranges if x[1]<=s<=x[2]]
    print(hex(s), hits[0][0] if hits else 'NOFUNC', [hex(x[1])+'-'+hex(x[2]) for x in hits[:1]])
