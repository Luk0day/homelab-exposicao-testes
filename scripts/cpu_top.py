"""Resume arquivos do `top -b` gravados durante cada rodada.

Uso: python3 cpu_top.py /tmp/top_*.txt
Para cada arquivo, informa o pico de uso total do processador (100 - idle) e o
pico do processo tailscaled e da soma dos processos sshd, em % de um núcleo.
"""
import re
import sys

for f in sys.argv[1:]:
    idle, ts, sd_max, atual = [], 0.0, 0.0, 0.0
    for linha in open(f, errors="ignore"):
        if linha.startswith("top -"):
            sd_max, atual = max(sd_max, atual), 0.0
        m = re.search(r"([\d.]+)\s+id", linha)
        if linha.startswith("%Cpu") and m:
            idle.append(float(m.group(1)))
        p = linha.split()
        if len(p) >= 12 and p[0].isdigit():
            try:
                cpu = float(p[8].replace(",", "."))
            except ValueError:
                continue
            if p[-1] == "tailscaled":
                ts = max(ts, cpu)
            if p[-1].startswith("sshd"):
                atual += cpu
    sd_max = max(sd_max, atual)
    total = max((100 - x for x in idle), default=0)
    print(f"{f}: cpu_total_max={total:.1f}% tailscaled_max={ts:.1f}% sshd_max={sd_max:.1f}%")
