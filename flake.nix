{
  description = "A Haskell development environment using Cabal";

  inputs
  = { nixpkgs.url = "github:NixOS/nixpkgs/release-25.05";
      flake-utils.url = "github:numtide/flake-utils";
    };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let pkgs = import nixpkgs { inherit system;
                                  config.allowUnfree = true; };
          haskellPackages = pkgs.haskell.packages.ghc982;  # Change to your preferred GHC version, e.g., ghc944

        # Override to include your project and dependencies
        myHaskellPackages = haskellPackages.override {
          overrides = hself: hsuper: {
            # Use callCabal2nix for your project if it has a .cabal file
            teintes = hself.callCabal2nix "teintes" ./. {};
          };
        };
      in
      {
        packages.default = myHaskellPackages.teintes;

        devShells.default = myHaskellPackages.shellFor {
          # Include your project package
          packages = p: [ p.teintes ];

          # Tools for development
          buildInputs = with pkgs; [
            cabal-install
            # haskell-language-server  # For IDE integration like VSCode
            # ghcid  # For live reloading
            hlint  # Linter
            haskellPackages.threadscope
            # Add more tools as needed, e.g., ormolu for formatting
          ];

          # Optional: Set environment variables
          shellHook = ''
            echo "Welcome to the Haskell dev environment!"
            echo "Run 'cabal build' to build the project."
          '';
        };
      }
    );
}
