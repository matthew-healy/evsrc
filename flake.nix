{
  description = "playing with event sourcing";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
    utils.url = "github:numtide/flake-utils";
    git-hooks.url = "github:cachix/git-hooks.nix";
  };

  outputs = { self, nixpkgs, utils, git-hooks }: utils.lib.eachDefaultSystem(system:
    let
      pkgs = import nixpkgs { inherit system; };

      on-pre-commit = git-hooks.lib.${system}.run {
        src = ./.;

        hooks = {
          nixfmt-rfc-style.enable = true;
          prettier.enable = true;
          eslint.enable = true;
        };
      };
    in {
      checks.pre-commit = on-pre-commit;

      formatter =
        let
          config = on-pre-commit.config;
          inherit (config) package configFile;
          script = ''
            ${pkgs.lib.getExe package} run --all-files --config ${configFile}
          '';
        in
        pkgs.writeShellScriptBin "pre-commit-run" script;
      
      devShells.default = pkgs.mkShell {
        nativeBuildInputs = with pkgs; [
          bun
          typescript-language-server
        ] ++ on-pre-commit.enabledPackages;
      };
    }
  );
}
