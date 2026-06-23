{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { self, nixpkgs}:
    let
      system = "x86_64-linux";
      lib = nixpkgs.lib;
      pkgs = import nixpkgs { inherit system; };
      python = pkgs.python313;
      deps = with pkgs.python313Packages; [
        jsbeautifier
        termcolor
        pycryptodomex
        ratelimit
        requests
      ];
      version = "2.3.0";
      jwtToolPkg = python.pkgs.buildPythonApplication {
        inherit version;
        pname = "jwt_tool.py";
        src = pkgs.fetchFromGitHub {
          owner = "ticarpi";
          repo = "jwt_tool";
          rev = "v${version}";
          sha256 = "sha256-hro7Big55b26BW3hyr8pE7f8vq/ley+M4Yiuk9SJObg=";
        };
        propagatedBuildInputs = deps;
        doCheck = false;
        pyproject = false;
        build-system = [ python.pkgs.setuptools ];
        nativeBuildInputs = deps;
        postInstall = ''
          mkdir -p $out/bin
          cp -r ./* $out/bin
          '';
      };
    in
    {
      packages.${system}.default = jwtToolPkg;

    };
}



