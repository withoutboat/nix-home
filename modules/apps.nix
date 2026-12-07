{ lib, pkgs, ... }:

let
  version = "1.1.19";

  github-copilot-desktop-unwrapped = pkgs.appimageTools.wrapType2 {
    pname = "github-copilot-unwrapped";
    inherit version;

    src = pkgs.fetchurl {
      url = "https://github.com/github/app/releases/download/v${version}/GitHub-Copilot-linux-x64.AppImage";
      hash = "sha256-aPbjY2ufweNG7VK04pXfq+Jod+VTWhtynwU6UYqNDmI=";
    };

    extraPkgs = pkgs: with pkgs; [
      webkitgtk_4_1
      glib-networking
      openssl
      curl
      git
    ];

    extraInstallCommands = ''
      install -m 444 -D ${desktopItem}/share/applications/github-copilot.desktop $out/share/applications/github-copilot.desktop
    '';
  };

  desktopItem = pkgs.makeDesktopItem {
    name = "github-copilot";
    desktopName = "GitHub Copilot";
    comment = "Tauri Copilot Application";
    exec = "github-copilot %u";
    icon = "github-copilot";
    terminal = false;
    startupWMClass = "github";
    categories = [ "Development" ];
    mimeTypes = [
      "x-scheme-handler/github-app"
      "x-scheme-handler/ghapp"
      "x-scheme-handler/gh"
    ];
  };

  github-copilot-desktop = pkgs.symlinkJoin {
    name = "github-copilot-${version}";
    paths = [
      (pkgs.writeShellScriptBin "github-copilot" ''
        fix_copilot_git() {
          local dir="$1"
          mkdir -p "$dir"
          if [ ! -L "$dir/bin" ] || [ "$(readlink "$dir/bin")" != "${pkgs.git}/bin" ]; then
            rm -rf "$dir/bin" "$dir/libexec"
            ln -sfn "${pkgs.git}/bin" "$dir/bin"
            ln -sfn "${pkgs.git}/libexec" "$dir/libexec"
          fi
        }

        for dir in "$HOME/.cache"/github-copilot-git-*; do
          if [ -d "$dir" ]; then
            fix_copilot_git "$dir"
          fi
        done
        fix_copilot_git "$HOME/.cache/github-copilot-git-2.53.0-4"

        exec "${github-copilot-desktop-unwrapped}/bin/github-copilot-unwrapped" "$@"
      '')
      github-copilot-desktop-unwrapped
    ];
  };
  proxychainsConfig = pkgs.writeText "proxychains.conf" ''
    strict_chain
    proxy_dns

    [ProxyList]
    socks5 127.0.0.1 25344
  '';

  slack-proxied = pkgs.symlinkJoin {
    name = "slack-proxied";
    paths = [ pkgs.slack ];
    postBuild = ''
      rm -f $out/bin/slack
      cat > $out/bin/slack <<'EOF'
      #!${pkgs.runtimeShell}
      exec ${pkgs.slack}/bin/slack --proxy-server=socks5://127.0.0.1:25344 "$@"
      EOF
      chmod 755 $out/bin/slack

      mkdir -p $out/share/applications
      rm -f $out/share/applications/slack.desktop
      cp -L ${pkgs.slack}/share/applications/slack.desktop $out/share/applications/slack.desktop
      substituteInPlace $out/share/applications/slack.desktop \
        --replace-fail "${pkgs.slack}/bin/slack" "$out/bin/slack"
    '';
    meta.priority = 1;
  };

  telegram-proxied = pkgs.symlinkJoin {
    name = "telegram-desktop-proxied";
    paths = [ pkgs.telegram-desktop ];
    postBuild = ''
      mkdir -p $out/bin
      for name in telegram-desktop Telegram; do
        cat > "$out/bin/$name" <<'EOF'
      #!${pkgs.runtimeShell}
      exec ${pkgs.proxychains-ng}/bin/proxychains4 -f ${proxychainsConfig} ${pkgs.telegram-desktop}/bin/Telegram "$@"
      EOF
        chmod 755 "$out/bin/$name"
      done

      for desktop in $out/share/applications/*.desktop; do
        [ -e "$desktop" ] || continue
        cp -L "$desktop" "$desktop.tmp"
        rm -f "$desktop"
        sed "s#^Exec=.*#Exec=$out/bin/telegram-desktop %u#" "$desktop.tmp" > "$desktop"
        chmod 644 "$desktop"
        rm -f "$desktop.tmp"
      done
    '';
    meta.priority = 1;
  };

  chromium-proxied = pkgs.symlinkJoin {
    name = "chromium-proxied";
    paths = [ pkgs.chromium ];
    postBuild = ''
      rm -f $out/bin/chromium
      cat > $out/bin/chromium <<'EOF'
      #!${pkgs.runtimeShell}
      exec ${pkgs.chromium}/bin/chromium --proxy-server=socks5://127.0.0.1:25344 "$@"
      EOF
      chmod 755 $out/bin/chromium

      for desktop in $out/share/applications/*.desktop; do
        [ -e "$desktop" ] || continue
        cp -L "$desktop" "$desktop.tmp"
        rm -f "$desktop"
        sed "s#^Exec=.*#Exec=$out/bin/chromium %U#" "$desktop.tmp" > "$desktop"
        chmod 644 "$desktop"
        rm -f "$desktop.tmp"
      done
    '';
    meta.priority = 1;
  };
in
{
  home.packages = [
    telegram-proxied
    pkgs.zoom-us
    slack-proxied
    chromium-proxied
    github-copilot-desktop
  ];

  home.activation.copilotGitFix = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    fix_copilot_git() {
      local dir="$1"
      mkdir -p "$dir"
      if [ ! -L "$dir/bin" ] || [ "$(readlink "$dir/bin")" != "${pkgs.git}/bin" ]; then
        rm -rf "$dir/bin" "$dir/libexec"
        ln -sfn "${pkgs.git}/bin" "$dir/bin"
        ln -sfn "${pkgs.git}/libexec" "$dir/libexec"
      fi
    }

    for dir in "$HOME/.cache"/github-copilot-git-*; do
      if [ -d "$dir" ]; then
        fix_copilot_git "$dir"
      fi
    done
    fix_copilot_git "$HOME/.cache/github-copilot-git-2.53.0-4"
  '';
}
