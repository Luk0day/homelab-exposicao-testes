# Teste com retransmissão (DERP) forçada

Para estimar o pior caso de acesso remoto, um contêiner foi configurado
temporariamente para não usar conexões diretas (UDP), o que obriga o tráfego a
passar pelo servidor de retransmissão (DERP) mais próximo.

No contêiner de destino (Debian, pacote oficial do Tailscale):

```bash
cp -p /etc/default/tailscaled /root/tailscaled.default.bak
echo "TS_DEBUG_ALWAYS_USE_DERP=true" >> /etc/default/tailscaled
systemctl restart tailscaled
```

Na estação, confirme com `tailscale status` que o nó aparece como `relay "sao"`
e repita `latencia.ps1` e `vazao_tcp.ps1` apenas pelo endereço da tailnet.

Para desfazer:

```bash
cp -p /root/tailscaled.default.bak /etc/default/tailscaled
systemctl restart tailscaled
```

Depois, `tailscale status` deve voltar a mostrar `direct`.
