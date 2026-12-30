{
  description = "Live workspace overview for sway";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;
      inherit (lib.importTOML ./Cargo.toml) package workspace;

      forAllSystems =
        f: lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: {
        default = pkgs.rustPlatform.buildRustPackage {
          pname = package.name;
          version = "${package.version}+${self.shortRev or self.dirtyShortRev}";

          src = self;
          cargoLock.lockFile = ./Cargo.lock;

          nativeBuildInputs = [ pkgs.pkg-config ];
          buildInputs = [ pkgs.libxkbcommon ];
          nativeCheckInputs = [ pkgs.fontconfig ];

          env.FONTCONFIG_FILE = pkgs.makeFontsConf { fontDirectories = [ pkgs.dejavu_fonts ]; };

          meta = {
            inherit (package) description;
            homepage = workspace.package.repository;
            license = lib.getLicenseFromSpdxId workspace.package.license;
            mainProgram = package.name;
            platforms = lib.platforms.linux;
          };
        };
      });
    };
}
