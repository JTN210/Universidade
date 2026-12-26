import sys, os, subprocess, datetime
pcap, title = sys.argv[1], sys.argv[2]
dests = sys.argv[3:]  # "8.8.8.8:D1"
# IPs mudam a cada "up": NM="ip=gNB,ip=I-UPF,ip=PSA-UPF" sobrepõe os de execucao1/O3
NM = dict(x.split("=") for x in os.environ["NM"].split(",")) if "NM" in os.environ else {"10.100.200.15":"gNB","10.100.200.4":"I-UPF","10.100.200.5":"PSA-UPF"}
IFACE = {frozenset(["gNB","I-UPF"]):"N3", frozenset(["I-UPF","PSA-UPF"]):"N9"}
out = subprocess.run(["tshark","-r",pcap,"-Y","icmp","-T","fields","-E","separator=|",
    "-e","frame.number","-e","frame.time_epoch","-e","ip.src","-e","ip.dst","-e","gtp.teid",
    "-e","icmp.type","-e","icmp.seq","-e","frame.len"],capture_output=True,text=True).stdout
print(f"# {title}  ({pcap.split('/')[-1]})")
for d in dests:
    ip, name = d.split(":")
    print(f"\n## {name} = {ip}")
    print(f"{'frame':>6} {'hora (Z)':<13} {'if':<3} {'troço':<20} {'TEID':<11} {'pacote interior':<26} {'ICMP':<6} seq len")
    for l in out.splitlines():
        n,t,s,dd,teid,typ,seq,ln = l.split("|")
        sa, da = s.split(","), dd.split(",")
        if ip not in (sa[-1], da[-1]): continue
        ts = datetime.datetime.fromtimestamp(float(t), datetime.timezone.utc).strftime("%H:%M:%S.%f")[:-3]
        kind = "req" if typ.startswith("8") else "reply"
        if teid:
            o1, o2 = NM.get(sa[0],sa[0]), NM.get(da[0],da[0])
            itf = IFACE.get(frozenset([o1,o2]),"?")
            print(f"{n:>6} {ts:<13} {itf:<3} {o1+'->'+o2:<20} {teid.split(',')[0]:<11} {sa[-1]+'->'+da[-1]:<26} {kind:<6} {seq.split(',')[0]:>3} {ln}")
        else:
            o1, o2 = NM.get(sa[0],sa[0]), NM.get(da[0],da[0])
            print(f"{n:>6} {ts:<13} {'N6':<3} {o1+'->'+o2:<20} {'(sem GTP)':<11} {sa[0]+'->'+da[0]:<26} {kind:<6} {seq.split(',')[0]:>3} {ln}")
