# Exposição de serviços de um homelab à internet: dados e scripts

Material de apoio do resumo expandido **"Exposição de serviços de um homelab à internet:
análise comparativa entre redirecionamento de portas, Tailscale e Cloudflare Tunnel"**,
de Lucas Gomes da Silva Lins e Kathlyn Letícia dos Santos, apresentado ao
1º Prêmio de Escrita Acadêmica da APONTI Academy (2026).

O repositório reúne os dados brutos e os scripts usados nos testes práticos, para que
as medições possam ser conferidas e repetidas em outros ambientes.

## Ambiente

- Servidor: Intel Core i5-3570 (4 núcleos), 16 GB, Proxmox VE, contêineres LXC de 2 núcleos.
- Estação: Windows, ligada por cabo (1 Gbps) à rede local.
- Conexão residencial sob CGNAT (primeiro salto após o roteador em 100.64.0.0/10).
- Tailscale 1.106 instalado individualmente em cada contêiner, sem roteador de sub-rede.

Os nomes dos serviços e os endereços IP reais foram omitidos: nos dados, os nós aparecem
como `hipervisor` e `conteiner_a` a `conteiner_d`; nos scripts, os endereços entram como parâmetros.

## Conteúdo

| Caminho | O que é |
|---|---|
| `dados/testes_2026-12-02.csv` | Medições da 1ª sessão (diagnóstico, latência, scp, Cloudflare Quick Tunnel) |
| `dados/testes_2026-12-16.csv` | Medições da 2ª sessão (latência, scp, TCP memória a memória, CPU, retransmissão forçada, ACL) |
| `scripts/tcp_receptor.py` / `tcp_emissor.py` | Medidor TCP memória a memória, equivalente simplificado ao iperf3 |
| `scripts/vazao_tcp.ps1` | 5 rodadas alternadas rede local x Tailscale com o medidor TCP |
| `scripts/vazao_scp.ps1` | 5 rodadas alternadas de cópia scp de 300 MB |
| `scripts/latencia.ps1` | 50 pacotes ICMP por caminho, com mediana e p95 |
| `scripts/cpu_top.py` | Resumo de arquivos do `top -b` gravados durante as rodadas |
| `scripts/retransmissao_forcada.md` | Como forçar e desfazer o uso do servidor de retransmissão (DERP) |
| `politica-tailscale-exemplo.hujson` | Política de acesso aplicada, com nomes e endereços de exemplo |

## Como repetir

1. No destino: `python3 scripts/tcp_receptor.py 99`
2. Na estação: `.\scripts\vazao_tcp.ps1 -IpLan <ip_local> -IpTailscale <ip_tailnet>`
3. Para registrar a CPU do servidor, rode em paralelo `top -b -d 0.5 -n 40 -w 200 > /tmp/top_<rotulo>.txt`
   e depois `python3 scripts/cpu_top.py /tmp/top_*.txt`.

## Observações de método

- O scp ficou limitado pelo disco e pela própria cifragem do SSH (cerca de 550 a 610 Mbit/s nos dois
  caminhos) e por isso mascarou o custo do túnel. A medição TCP memória a memória mostrou
  947 Mbit/s na rede local e 337 Mbit/s pelo Tailscale.
- Os testes da 2ª sessão partiram da própria rede local. O teste com retransmissão forçada simula
  o pior caso de acesso externo; não substitui uma medição a partir de outra rede.

## Licença

Código sob licença MIT; dados sob CC BY 4.0. Ao reutilizar, cite o resumo expandido.
