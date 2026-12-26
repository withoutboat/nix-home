{ pkgs, ... }:

let
  proxychainsConfig = pkgs.writeText "awg-proxychains.conf" ''
    strict_chain
    proxy_dns

    [ProxyList]
    socks5 127.0.0.1 25344
  '';

  awgProxyLaunch = pkgs.writeShellScriptBin "awg-proxy-launch" ''
    mode="$1"
    shift

    case "$mode" in
      proxychains)
        if ${pkgs.systemd}/bin/systemctl is-active --quiet awg-wireproxy.service; then
          exec ${pkgs.proxychains-ng}/bin/proxychains4 -q -f ${proxychainsConfig} "$@"
        fi
        exec "$@"
        ;;
      chromium)
        program="$1"
        shift

        if ${pkgs.systemd}/bin/systemctl is-active --quiet awg-wireproxy.service; then
          exec "$program" --proxy-server=socks5://127.0.0.1:25344 "$@"
        fi
        exec "$program" "$@"
        ;;
      *)
        echo "awg-proxy-launch: unknown mode: $mode" >&2
        exit 64
        ;;
    esac
  '';
in
{
  home.packages = [ awgProxyLaunch ];
}
