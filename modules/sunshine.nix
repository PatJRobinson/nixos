{...}: {
  services.sunshine = {
    enable = false;
    autoStart = false;
    capSysAdmin = false;
    openFirewall = false;
  };
}
