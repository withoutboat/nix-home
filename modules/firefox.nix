{ pkgs, ... }:

{
  programs.firefox = {
    enable = true;

    profiles.default = {
      id = 0;
      isDefault = true;
      name = "default";

      extensions.packages = with pkgs.nur.repos.rycee.firefox-addons; [
        ublock-origin
        bitwarden
      ];

      settings = {
        "browser.startup.page" = 3; # keep prev sessions
        "browser.aboutConfig.showWarning" = false;
        "datareporting.healthreport.uploadEnabled" = false; # disable telemetry
        "privacy.trackingprotection.enabled" = true;
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;

        "network.proxy.type" = 1;
        "network.proxy.socks" = "127.0.0.1";
        "network.proxy.socks_port" = 25344;
        "network.proxy.socks_version" = 5;
        "network.proxy.socks_remote_dns" = true;
        "network.proxy.no_proxies_on" = "localhost, 127.0.0.1, ::1";
        "network.proxy.failover_direct" = false;
      };
    };
  };
}
