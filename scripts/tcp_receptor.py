"""Receptor TCP memória a memória (equivalente simplificado ao servidor do iperf3).

Uso (no servidor):  python3 tcp_receptor.py [conexoes] [porta]
Aceita N conexões em sequência, descarta os dados recebidos e devolve ao
emissor o total de bytes lidos, sem gravar nada em disco.
"""
import socket
import sys

n = int(sys.argv[1]) if len(sys.argv) > 1 else 10
porta = int(sys.argv[2]) if len(sys.argv) > 2 else 5201

s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.setsockopt(socket.SOL_SOCKET, socket.SO_RCVBUF, 4 * 1024 * 1024)
s.bind(("0.0.0.0", porta))
s.listen(1)
s.settimeout(900)
buf = bytearray(1 << 20)
for _ in range(n):
    c, addr = s.accept()
    total = 0
    while True:
        k = c.recv_into(buf)
        if not k:
            break
        total += k
    c.sendall(str(total).encode())
    c.close()
    print(addr[0], total, flush=True)
s.close()
