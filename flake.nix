{
  description = "Linux StatusNotifier tray app for coding agent status";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
        pythonEnv = pkgs.python3.withPackages (
          ps: with ps; [
            pygobject3
            requests
            pyxdg
            dbus-python
          ]
        );
        girPath = pkgs.lib.makeSearchPath "lib/girepository-1.0" [
          pkgs.glib
          pkgs.gtk3
          pkgs.libayatana-appindicator
          pkgs.gobject-introspection
          pkgs.pango
          pkgs.cairo
          pkgs.harfbuzz
          pkgs.gdk-pixbuf
          pkgs.atk
        ];
        libraryPath = pkgs.lib.makeLibraryPath [
          pkgs.glib
          pkgs.gtk3
          pkgs.libayatana-appindicator
          pkgs.pango
          pkgs.cairo
          pkgs.harfbuzz
          pkgs.gdk-pixbuf
          pkgs.atk
        ];
        package = pkgs.writeShellApplication {
          name = "agents-status-tray";
          runtimeInputs = [
            pythonEnv
            pkgs.bash
            pkgs.coreutils
            pkgs.curl
            pkgs.glib
            pkgs.gtk3
            pkgs.jq
            pkgs.libayatana-appindicator
            pkgs.sqlite
            pkgs.xdg-utils
          ];
          text = ''
            export GI_TYPELIB_PATH="${girPath}''${GI_TYPELIB_PATH:+:$GI_TYPELIB_PATH}"
            export LD_LIBRARY_PATH="${libraryPath}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
            exec ${pythonEnv}/bin/python ${./src/agents_status_tray.py} "$@"
          '';
        };
      in
      {
        packages.default = package;
        packages.agents-status-tray = package;

        apps.default = {
          type = "app";
          program = "${package}/bin/agents-status-tray";
        };

        devShells.default = pkgs.mkShell {
          packages = [
            pythonEnv
            pkgs.gobject-introspection
            pkgs.glib
            pkgs.gtk3
            pkgs.libayatana-appindicator
            pkgs.pango
            pkgs.cairo
            pkgs.harfbuzz
            pkgs.gdk-pixbuf
            pkgs.atk
          ];
          shellHook = ''
            export GI_TYPELIB_PATH="${girPath}''${GI_TYPELIB_PATH:+:$GI_TYPELIB_PATH}"
            export LD_LIBRARY_PATH="${libraryPath}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
          '';
        };
      }
    );
}
