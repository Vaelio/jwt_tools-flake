{
  description = "Flake: Objection";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=25.05";
  };

  outputs = { self, nixpkgs}:
  let 
    system = "x86_64-linux";
    pkgs = import nixpkgs { inherit system; };
    python = pkgs.python312;
    deps = with pkgs; [
        python312Packages.termcolor
        python312Packages.pycryptodomex
        python312Packages.requests
        python312Packages.ratelimit
    ];
  in
  {

    packages.${system}.default = python.pkgs.buildPythonApplication rec {
      pname = "jwt_tool";
      version = "2.3.0";

      src = pkgs.fetchFromGitHub {
          owner = "ticarpi";
          repo = pname;
          hash = "sha256-hro7Big55b26BW3hyr8pE7f8vq/ley+M4Yiuk9SJObg=";
          tag = "v${version}";
      };

      pyproject = false;
      build-system = [ python.pkgs.setuptools ];
      propagatedBuildInputs = deps;
      nativeBuildInputs = deps;
      doCheck = false; # disable tests to keep it simple

      postInstall = ''
        mkdir -p $out/bin
        cp -r $src/* $out/bin/
        ln -s $out/bin/jwt_tool.py $out/bin/jwt_tool
      '';
    };

  };
}
