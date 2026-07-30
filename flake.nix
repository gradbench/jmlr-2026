{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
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
        nativeBuildInputs = [
          pkgs.texliveFull
        ];
      in
      {
        packages.default = pkgs.stdenvNoCC.mkDerivation {
          name = "resume-cv";
          src = ./.;
          inherit nativeBuildInputs;
          buildPhase = ''
            runHook preBuild
            latexmk -pdf
            runHook postBuild
          '';
          installPhase = ''
            runHook preInstall
            mkdir $out
            cp *.pdf $out
            runHook postInstall
          '';
        };
        devShells.default = pkgs.mkShellNoCC {
          inherit nativeBuildInputs;
        };
      }
    );
}
