# Vazão por cópia scp de um arquivo aleatório de 300 MB: rede local x Tailscale.
# Requer acesso SSH por chave ao destino. Observação do artigo: o scp é limitado
# pelo disco e pela própria cifragem do SSH, por isso mascara o custo do túnel.
param(
  [Parameter(Mandatory)] [string]$IpLan,
  [Parameter(Mandatory)] [string]$IpTailscale,
  [string]$Usuario = "root", [string]$Destino = "/root/teste300.bin", [int]$Rodadas = 5
)
$f = Join-Path $env:TEMP "teste300.bin"
if (-not (Test-Path $f)) {
  $b = New-Object byte[] (1MB); $rnd = [System.Random]::new(); $fs = [IO.File]::OpenWrite($f)
  for ($i = 0; $i -lt 300; $i++) { $rnd.NextBytes($b); $fs.Write($b, 0, $b.Length) }; $fs.Close()
}
foreach ($r in 1..$Rodadas) {
  foreach ($c in @(@{n="lan"; h=$IpLan}, @{n="tailscale"; h=$IpTailscale})) {
    $t = Measure-Command { scp -q -o BatchMode=yes $f "$Usuario@$($c.h):$Destino" }
    "$($c.n),$r,$([math]::Round($t.TotalSeconds,2)) s,$([math]::Round(300*8*1.048576/$t.TotalSeconds,1)) Mbit/s"
  }
}
Remove-Item $f
