# Vazão TCP memória a memória: rede local x Tailscale, N rodadas alternadas.
# Pré-requisito: tcp_receptor.py rodando no destino (python3 tcp_receptor.py 99).
# Opcional: registre a CPU do servidor durante cada rodada com
#   top -b -d 0.5 -n 40 -w 200 > /tmp/top_<rotulo>.txt   (e depois cpu_top.py)
param(
  [Parameter(Mandatory)] [string]$IpLan,        # ex.: 192.168.x.y do destino
  [Parameter(Mandatory)] [string]$IpTailscale,  # ex.: 100.x.y.z do destino
  [int]$Rodadas = 5, [double]$Duracao = 8
)
$emissor = Join-Path $PSScriptRoot "tcp_emissor.py"
foreach ($r in 1..$Rodadas) {
  foreach ($c in @(@{n="lan"; h=$IpLan}, @{n="tailscale"; h=$IpTailscale})) {
    $o = python $emissor $c.h $Duracao 131072
    "$($c.n),$r,$o"
  }
}
