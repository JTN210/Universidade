import sys, subprocess, collections
for p in sys.argv[1:]:
    out = subprocess.run(["tshark","-r",p,"-T","fields","-E","separator=|","-e","ip.src","-e","ip.dst","-e","icmp.type"],capture_output=True,text=True).stdout
    c = collections.Counter(tuple(l.split("|")) for l in out.splitlines())
    print(f"# {p.split('/')[-1]}: {sum(c.values())} pacotes")
    for (s,d,t),k in sorted(c.items()): print(f"   {s:>10} -> {d:<10} icmp type {t}: {k}")
