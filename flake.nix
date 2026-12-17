{
  description = "Seeded permuted-block randomization lists for small clinical trials, with a sealed list and an audit log";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      forAllSystems = nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed;
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.python3Packages.buildPythonApplication (finalAttrs: {
            pname = "blockrandom";
            version = "0.1.0";
            pyproject = true;

            src = pkgs.fetchPypi {
              inherit (finalAttrs) pname version;
              hash = "sha256-9L+9P7OhcYRXWRecn474lx/axJxGV52dAn6OFTLUHVI=";
            };

            build-system = with pkgs.python3Packages; [ setuptools ];

            pythonImportsCheck = [ "blockrandom" ];

            doInstallCheck = true;

            installCheckPhase = ''
              runHook preInstallCheck

              $out/bin/blockrandom --help > /dev/null

              runHook postInstallCheck
            '';

            meta = {
              description = "Seeded permuted-block randomization lists for small clinical trials, with a sealed list and an audit log";
              homepage = "https://github.com/RakTikoo/blockrandom";
              license = pkgs.lib.licenses.mit;
            };
          });
        }
      );

      apps = forAllSystems (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/blockrandom";
          meta = {
            description = "Seeded permuted-block randomization lists for small clinical trials, with a sealed list and an audit log";
          };
        };
      });
    };
}
