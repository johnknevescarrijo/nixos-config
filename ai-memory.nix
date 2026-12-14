{
  services.ai-memory = {
    enable = true;
    enableWeb = true;
    settings = {
      allowed_hosts = [
        "localhost"
        "127.0.0.1"
        "::1"
      ];
      log_level = "info";
    };
  };
}
