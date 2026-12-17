"""Emissor TCP memória a memória (equivalente simplificado ao cliente do iperf3).

Uso (na estação):  python tcp_emissor.py <host> [duracao_s] [bloco_bytes] [porta]
Envia blocos de memória por um único fluxo TCP durante a duração indicada e
calcula a vazão a partir do total confirmado pelo receptor.
Configuração usada no artigo: duração 8 s, blocos de 131072 bytes (128 KiB).
"""
import socket
import sys
import time

host = sys.argv[1]
dur = float(sys.argv[2]) if len(sys.argv) > 2 else 8
bloco = int(sys.argv[3]) if len(sys.argv) > 3 else 131072
porta = int(sys.argv[4]) if len(sys.argv) > 4 else 5201

buf = b"\x5a" * bloco
s = socket.create_connection((host, porta), timeout=30)
t0 = time.perf_counter()
while time.perf_counter() - t0 < dur:
    s.sendall(buf)
s.shutdown(socket.SHUT_WR)
recebido = int(s.recv(64).decode())
t1 = time.perf_counter()
s.close()
print(f"{host},{recebido},{t1 - t0:.3f},{recebido * 8 / (t1 - t0) / 1e6:.1f} Mbit/s", flush=True)
