{
  lib,
  pkgs,
  ...
}:
let
  root = ../website;
  nodejs = pkgs.nodejs_24;
  src = lib.fileset.toSource {
    inherit root;
    fileset = lib.fileset.unions [
      (root + "/package.json")
      (root + "/package-lock.json")
      (root + "/tsconfig.json")
      (root + "/vite.config.ts")
      (root + "/index.html")
      (root + "/.oxlintrc.json")
      (root + "/.oxfmtrc.json")
      (root + "/src")
      (root + "/plugins")
      (root + "/content")
      (root + "/public")
      (root + "/test")
    ];
  };
  website = pkgs.buildNpmPackage {
    pname = "sickle-website";
    version = "0.1.0";
    inherit nodejs src;
    npmDepsHash = "sha256-EeaHeC62aMe/3vBawhohT0kg4lgDJeYWDPtN9+QPAas=";
    npmBuildScript = "build";
    dontNpmInstall = true;
    nativeBuildInputs = lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.patchelf;
    preBuild = ''
      export HOME="$TMPDIR"
    ''
    # The linter for types comes as a program that looks for the loader of an ordinary Linux.
    + lib.optionalString pkgs.stdenv.hostPlatform.isLinux ''
      for program in node_modules/@oxlint-tsgolint/*/tsgolint; do
        if patchelf --print-interpreter "$program" >/dev/null 2>&1; then
          chmod u+w "$program"
          patchelf --set-interpreter "$(cat "$NIX_CC/nix-support/dynamic-linker")" "$program"
        fi
      done
    ''
    + ''
      npm run check
      npm run lint
      npm run fmt:check
      npm test
    '';
    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      cp -r dist/. "$out/"
      runHook postInstall
    '';
  };
in
{
  flake.packages.website = website;
  flake.output.checks.website = website;

  tasks.website-dev = {
    description = "Run the website's development server";
    body = ''
      set -euo pipefail
      cd "$(${pkgs.git}/bin/git rev-parse --show-toplevel)/website"
      HOME="$(mktemp -d)"
      export HOME
      ${nodejs}/bin/npm ci --no-fund --no-audit
      ${nodejs}/bin/npm run dev
    '';
  };
}
