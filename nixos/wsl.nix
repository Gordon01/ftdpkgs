# Compose the WSL machine; add WSL-specific integration and workload choices here,
# keeping shared user configuration in reusable modules.
{
  inputs,
  linuxUser,
  self,
  ...
}:
{
  flake.nixosConfigurations.wsl = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      ({ pkgs, ... }: {
        imports = [
          self.modules.nixos.home-assistant
          self.modules.nixos.asergeev
          self.modules.nixos.base
          self.modules.nixos.network
          inputs.nixos-wsl.nixosModules.default
        ];

        wsl = {
          enable = true;
          defaultUser = linuxUser;
          usbip.enable = true;
        };

        services.openssh.settings = {
          X11Forwarding = true;
          X11UseLocalhost = true;
        };

        programs.ssh.knownHosts.home-assistant-cloud.publicKey =
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHBfHh46NeR09gQtc846P52V4eZyzk5KCaa5f2oHS+/Q";

        systemd.services.home-assistant-cloud-tunnel = {
          description = "Reverse SSH tunnel for public Home Assistant access";
          wantedBy = [ "multi-user.target" ];
          wants = [ "network-online.target" ];
          after = [ "network-online.target" ];
          serviceConfig = {
            User = linuxUser;
            ExecStart = "${pkgs.openssh}/bin/ssh -NT -o BatchMode=yes -o ExitOnForwardFailure=yes -o ConnectTimeout=15 -o ServerAliveInterval=30 -o ServerAliveCountMax=3 -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/dev/null -o GlobalKnownHostsFile=/etc/ssh/ssh_known_hosts -o HostKeyAlias=home-assistant-cloud -o IdentitiesOnly=yes -i /home/${linuxUser}/.ssh/home-assistant-cloud-tunnel -R 127.0.0.1:18123:127.0.0.1:8123 ${linuxUser}@45.151.30.139";
            Restart = "always";
            RestartSec = 5;
          };
        };

        services.mosquitto = {
          enable = true;
          persistence = true;
          listeners = [
            {
              address = "127.0.0.1";
              port = 1883;
              settings.listener_allow_anonymous = true;
              omitPasswordAuth = true;
              acl = [
                "topic read homeassistant/#"
                "topic write homeassistant/status"
                "topic write homeassistant/+/+/config"
                "topic read plestev/mac-dev/#"
                "topic write plestev/mac-dev/availability"
                "topic write plestev/mac-dev/+/+"
                "topic write plestev/mac-dev/+/+/state"
                "topic write plestev/mac-dev/+/+/set"
              ];
            }
          ];
        };

        systemd.services.mosquitto-tailnet = {
          description = "Expose the loopback MQTT broker to the tailnet";
          wantedBy = [
            "multi-user.target"
            "tailscaled.service"
          ];
          partOf = [ "tailscaled.service" ];
          wants = [ "mosquitto.service" ];
          after = [
            "tailscaled.service"
            "mosquitto.service"
          ];
          serviceConfig = {
            ExecStart = "${pkgs.tailscale}/bin/tailscale serve --yes --tcp=1883 tcp://127.0.0.1:1883";
            Restart = "always";
            RestartSec = 5;
          };
        };

        environment.systemPackages = [ pkgs.xorg.xauth ];

        nixpkgs.hostPlatform = "x86_64-linux";
        system.stateVersion = "25.05";
        networking = {
          hostName = "wsl";
          proxy = {
            default = "http://127.0.0.1:10809";
            noProxy = "127.0.0.1,localhost,::1";
          };
        };

        nix.settings = {
          extra-platforms = [
            "x86_64-linux"
            "riscv64-linux"
          ];
          trusted-users = [ linuxUser ];
          substituters = [ "https://mirror.yandex.ru/nixos" ];
        };

        boot.binfmt.emulatedSystems = [ "riscv64-linux" ];
      })
    ];
  };
}
