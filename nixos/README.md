## Initial installation

```sh
nix run github:nix-community/nixos-anywhere -- \
  --flake .#cloud \
  --target-host user@host \
  --build-on remote
```

## Apply configuration updates

Each host builds its own system over SSH through the `cloud`/`wsl` SSH aliases:

```sh
nix run .#deploy -- cloud
nix run .#deploy -- wsl
```

## Home Assistant public access

Home Assistant on WSL is available at <http://45.151.30.139:8123/> without
Tailscale on the client. This is public HTTP: credentials and traffic between
the client and cloud are unencrypted. Use a strong password and enable Home
Assistant multi-factor authentication.

WSL maintains a reverse SSH tunnel to a loopback-only port on cloud, which
forwards public TCP port 8123 through the tunnel. Both hosts must be online.
The tunnel uses the private key at `~asergeev/.ssh/home-assistant-cloud-tunnel`
on WSL; keep it private and retain it across reinstalls. If the cloud SSH host
key changes, verify the new key independently before updating its pinned key
in `wsl.nix`. To troubleshoot, check `systemctl status home-assistant-forward`
on cloud and `systemctl status home-assistant-cloud-tunnel home-assistant`
on WSL.

## Plestev MQTT development

Mosquitto accepts anonymous MQTT clients on WSL at `127.0.0.1:1883` for local
development. No secret files are needed. Local clients and clients with an SSH
tunnel share the same topic permissions; do not expose this listener to the
network. After deploying the WSL profile, check `systemctl status mosquitto` on
WSL.

In Home Assistant, add or reconfigure the **MQTT** integration with broker
`127.0.0.1` and port `1883`. Leave the MQTT username and password blank. Keep
the discovery prefix `homeassistant` and status topic `homeassistant/status`.
Home Assistant's own login is unchanged. To access its UI privately, open this
tunnel from the Mac and visit <http://127.0.0.1:18123/>:

```sh
ssh -NT -o ExitOnForwardFailure=yes -L 127.0.0.1:18123:127.0.0.1:8123 wsl
```

For Plestev on the Mac, keep this separate tunnel open while debugging:

```sh
ssh -NT -o ExitOnForwardFailure=yes -L 127.0.0.1:11883:127.0.0.1:1883 wsl
```

Use broker `127.0.0.1:11883` and installation ID `mac-dev` in Plestev's Mac
debug profile. Omit `username_env` and `password_env` from `[mqtt]`. SSH
encrypts traffic between hosts; MQTT itself only listens on loopback. After
Plestev subscribes, reload the Home Assistant MQTT integration if the simulated
devices are unavailable: Plestev waits for a fresh `online` announcement and
ignores retained presence in the debug profile.
