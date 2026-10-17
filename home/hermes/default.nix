{ config, pkgs, inputs, ... }:

let
  graphifyBase = pkgs.graphify;
  graphifyPython = pkgs.python3Packages.python;
  graphifyPythonPath = pkgs.lib.makeSearchPath graphifyPython.sitePackages (
    [ graphifyBase ]
    ++ pkgs.python3Packages.requiredPythonModules graphifyBase.propagatedBuildInputs
  );
  graphifySite = "${graphifyBase}/${graphifyPython.sitePackages}/graphify";
  graphifyLauncher = pkgs.writeShellScriptBin "graphify" ''
    export PYTHONPATH="${graphifyPythonPath}''${PYTHONPATH:+:$PYTHONPATH}"
    exec ${graphifyBase}/bin/graphify "$@"
  '';
  graphifyMcpLauncher = pkgs.writeShellScriptBin "graphify-mcp" ''
    export PYTHONPATH="${graphifyPythonPath}''${PYTHONPATH:+:$PYTHONPATH}"
    exec ${graphifyBase}/bin/graphify-mcp "$@"
  '';
  graphify = pkgs.symlinkJoin {
    name = "graphify-${graphifyBase.version}-hermes";
    paths = [ graphifyLauncher graphifyMcpLauncher ];
  };
in
{
  imports = [ inputs.hermes-agent.homeManagerModules.default ];

  # Install Graphify through the pinned nixpkgs package instead of the
  # imperative upstream installer. The wrapper preserves the complete Nix
  # Python path when Graphify re-execs itself with `python -m graphify`.
  # Its skill is linked into this Hermes profile so every new session
  # discovers it automatically.
  home.packages = [ graphify ];

  home.file = {
    ".hermes/profiles/matuz/skills/graphify/SKILL.md".source =
      "${graphifySite}/skill-claw.md";
    ".hermes/profiles/matuz/skills/graphify/references".source =
      "${graphifySite}/skills/claw/references";
  };

  programs.hermes-agent = {
    enable = true;

    desktop.enable = true;
  };

  services.hermes-agent = {
    enable = true;

    backend = {
      mode = "serve";
      port = 9119;
    };

    settings = {
      model = {
        provider = "openai-codex";

        # Pode trocar pelo modelo que quiser usar.
        default = "gpt-5.6";
      };

      auth = {
        # Recomendo false se você também usa o Codex CLI.
        # Evita Hermes e Codex brigando pelo mesmo refresh token.
        adopt_external_logins = false;

        # Opcional: usa OAuth normal pelo navegador.
        codex_login_flow = "browser";
      };

      agent = {
        reasoning_effort = "high";
      };

      toolsets = [ "all" ];

      terminal = {
        backend = "local";
        timeout = 180;
      };

      memory = {
        memory_enabled = true;
        user_profile_enabled = true;
      };
    };

    # No credential is required to evaluate/activate this module. Configure
    # authentication after installation, or opt in to an encrypted env file.
  };
}
