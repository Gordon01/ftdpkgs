# Compose the cloud machine; add host provisioning and workload choices here,
# keeping shared account and network policy in reusable modules.
{
  inputs,
  linuxUser,
  self,
  ...
}:
{
  flake.nixosConfigurations.cloud = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      ({ config, pkgs, ... }: {
        imports = [
          inputs.disko.nixosModules.disko
          self.modules.nixos.asergeev
          self.modules.nixos.base
          self.modules.nixos.network
        ];

        nixpkgs.hostPlatform = "x86_64-linux";
        system.stateVersion = "26.11";
        networking.hostName = "cloud";

        disko.devices.disk.main = {
          type = "disk";
          device = "/dev/vda";
          content = {
            type = "gpt";
            partitions = {
              bios = {
                size = "4M";
                type = "EF02";
              };
              swap = {
                size = "4G";
                content.type = "swap";
              };
              root = {
                size = "100%";
                content = {
                  type = "filesystem";
                  format = "ext4";
                  mountpoint = "/";
                };
              };
            };
          };
        };

        boot = {
          initrd.availableKernelModules = [
            "virtio_pci"
            "virtio_blk"
            "virtio_net"
            "ahci"
            "usbhid"
          ];
          loader.grub.enable = true;
        };

        networking.firewall = {
          allowedTCPPorts = [
            8123
            config.home-manager.users.${linuxUser}.services.rendezvous.httpPort
          ];
          allowedUDPPorts = [ config.home-manager.users.${linuxUser}.services.rendezvous.udpPort ];
        };

        systemd.services.home-assistant-forward = {
          description = "Forward public Home Assistant connections to WSL";
          wantedBy = [ "multi-user.target" ];
          wants = [ "network-online.target" ];
          after = [ "network-online.target" ];
          serviceConfig = {
            ExecStart = "${pkgs.socat}/bin/socat TCP4-LISTEN:8123,bind=0.0.0.0,reuseaddr,fork TCP4:127.0.0.1:18123";
            DynamicUser = true;
            Restart = "always";
            RestartSec = 5;
          };
        };

        security.sudo.wheelNeedsPassword = false;

        users.users.${linuxUser}.openssh.authorizedKeys = {
          keyFiles = [ ../keys/id_home_win.pub ];
          keys = [
            ''restrict,port-forwarding,permitopen="127.0.0.1:18123",permitlisten="127.0.0.1:18123",command="false" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAuIU/5Su6g7Q7VYKIXENkehpLmocL/NwZ9fLP5w1Ope home-assistant-cloud-tunnel''
          ];
        };

        home-manager.users.${linuxUser} = {
          imports = [ inputs.cource.homeModules.rendezvous ];
          services.rendezvous.enable = true;
        };
      })
    ];
  };
}
