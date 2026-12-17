# Latência ICMP (50 pacotes por caminho) com mínimo, mediana, p95 e máximo.
# Uso: .\latencia.ps1 -Nos @{hipervisor=@("192.168.x.2","100.a.b.c"); conteiner_a=@("ip_lan","ip_tailnet")}
param([Parameter(Mandatory)] [hashtable]$Nos, [int]$Pacotes = 50)
$pg = New-Object System.Net.NetworkInformation.Ping
foreach ($no in $Nos.Keys) {
  $ips = $Nos[$no]
  foreach ($k in 0, 1) {
    $v = @(); $perdidos = 0
    1..$Pacotes | ForEach-Object {
      $r = $pg.Send($ips[$k], 3000)
      if ($r.Status -eq 'Success') { $v += $r.RoundtripTime } else { $perdidos++ }
      Start-Sleep -Milliseconds 100
    }
    $s = $v | Sort-Object
    [pscustomobject]@{
      no = $no; caminho = @("lan", "tailscale")[$k]; min = $s[0]
      mediana = $s[[int][math]::Floor(($s.Count - 1) / 2)]
      p95 = $s[[int][math]::Floor(0.95 * ($s.Count - 1))]; max = $s[-1]; perdidos = $perdidos
    }
  }
}
