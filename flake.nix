{
  description = "SaeOS developer tools";
  inputs = {
    nixpkgs.follows = "mess/nixpkgs";
    mess.url = "github:sae-os/mess";
    yolo.url = "github:sae-os/yolo";
    goose.url = "github:sae-os/goose";
    drama.url = "github:sae-os/drama";
    ratconf.url = "github:sae-os/ratconf";
  };
  outputs = { self, nixpkgs, mess, yolo, goose, drama, ratconf }:
    let
      lib = nixpkgs.lib;
      eachSystem = lib.genAttrs [ "x86_64-linux" "aarch64-linux" ];
      toolsFor = system:
        lib.mapAttrs (_: tool: tool.packages.${system}.default)
          ({ inherit mess yolo goose ratconf; } // lib.optionalAttrs (system == "x86_64-linux") { inherit drama; });
    in {
      packages = eachSystem (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          tools = toolsFor system;
        in tools // {
          default = pkgs.buildEnv {
            name = "saeos-dev-tools";
            paths = builtins.attrValues tools;
            pathsToLink = [ "/bin" ];
          };
        });

      devShells = eachSystem (system:
        let pkgs = nixpkgs.legacyPackages.${system};
        in {
          default = pkgs.mkShell {
            packages = [ self.packages.${system}.default pkgs.git pkgs.gnumake pkgs.reuse ];
          };
        });

      checks = eachSystem (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          bundle = self.packages.${system}.default;
        in {
          inherit bundle;
          compatibility = pkgs.runCommand "dev-tools-compatibility" {
            nativeBuildInputs = [ bundle pkgs.git ];
          } ''
            export HOME=$TMPDIR
            cp ${mess}/examples/manifest.{sexp,lock} .
            cp ${yolo}/examples/yolo.sexp .
            mess validate --locked
            ratconf --help >/dev/null
            yolo validate --locked
            goose check --policy ${goose}/examples/policy.sexp --observations ${goose}/examples/observations.sexp
            ${lib.optionalString (system == "x86_64-linux") "drama --help"}
            touch "$out"
          '';
          license = pkgs.runCommand "dev-tools-license" { nativeBuildInputs = [ pkgs.reuse ]; } ''
            cd ${self}
            reuse lint
            touch "$out"
          '';
        });
    };
}
