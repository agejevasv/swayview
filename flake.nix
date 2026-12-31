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
          version = "${package.version}+${self.shortRev or self.dirtyShortRev or "dirty"}";

          src = self;
          cargoLock.lockFile = ./Cargo.lock;

          # Not a wrapper script: it would rename the process and break `pkill -x swayview`.
          postPatch = ''
            substituteInPlace src/fonts.rs \
              --replace-fail '"fc-match"' '"${lib.getExe' pkgs.fontconfig "fc-match"}"'
          '';

          nativeBuildInputs = [ pkgs.pkg-config ];
          buildInputs = [ pkgs.libxkbcommon ];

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
