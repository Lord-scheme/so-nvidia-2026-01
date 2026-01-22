{
  description = "tex-test";

  inputs = {
    nixpkgs = {
      url = "git+https://mirrors.tuna.tsinghua.edu.cn/git/nixpkgs.git?ref=nixpkgs-unstable&shallow=1";
    };

    flake-utils = {
      url = "github:numtide/flake-utils";
    };
  };

  outputs = {self, nixpkgs, flake-utils, ...}@inputs:
    flake-utils.lib.eachDefaultSystem(system: rec {
      pkgs = import nixpkgs {
        inherit system;
      };

      devShells.default =
      let
        tex = pkgs.texlive.combine {
          inherit (pkgs.texlive) scheme-medium xifthen ifmtarg framed paralist titlesec;
        };

        libPath = pkgs.lib.makeLibraryPath (with pkgs; [
          libGL libGLU libglvnd  libxcb glib
        ]);
      in pkgs.mkShell {
        packages = with pkgs; [
          tex
          texlab
          zotero

          typst typst-live tinymist typstyle
        ];

        env = {
          LD_LIBRARY_PATH = libPath;
        };
        # buildInputs = with nixpkgs.legacyPackages.${system}; [ texlive ];
        shellHook = ''
          echo "Scientific writing environment ready!"
          echo "Tools available: TeX Live, TexLab, Vim, Git, Zotero"
          echo "Use texlab as your LaTeX LSP server"
          exec fish
        '';
      };
    });

  nixConfig = {
    substituters = [
      "https://mirrors.cernet.edu.cn/nix-channels/store"
      "https://mirrors6.tuna.tsinghua.edu.cn/nix-channels/store"
      "https://mirrors.cernet.edu.cn/nix-channels/store"
      "https://ipv6.mirrors.ustc.edu.cn/nix-channels/store"
     ];
    # trusted-public-keys = [ "your-mirror-public-key" ];
  };
}
