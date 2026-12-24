# Define home automation behavior; add device integrations and automations here,
# keeping host provisioning in host profiles.
{
  flake.modules.nixos.home-assistant.services.home-assistant = {
    enable = true;
    extraComponents = [ "mqtt" ];
    config = {
      default_config = { };
      # modbus = [
      #   {
      #     name = "air";
      #     host = "192.168.1.113";
      #     type = "tcp";
      #     port = 502;
      #     sensors = [
      #       {
      #         name = "room_hum";
      #         slave = 40;
      #         address = 0;
      #         input_type = "holding";
      #         scan_interval = 1;
      #         data_type = "int16";
      #         unit_of_measurement = "%";
      #         scale = 0.1;
      #         precision = 1;
      #       }
      #       {
      #         name = "room_temp";
      #         slave = 40;
      #         address = 1;
      #         input_type = "holding";
      #         scan_interval = 1;
      #         data_type = "int16";
      #         unit_of_measurement = "°C";
      #         scale = 0.1;
      #         precision = 1;
      #       }
      #       {
      #         name = "room_co2";
      #         slave = 40;
      #         address = 2;
      #         input_type = "holding";
      #         scan_interval = 1;
      #         data_type = "int16";
      #         unit_of_measurement = "ppm";
      #       }
      #     ];
      #   }
      # ];
    };
  };
}
