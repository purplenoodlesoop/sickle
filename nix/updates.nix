# Where Sickle hears of its updates and where their files are, the digest of the two keys that sign them,
# the certificate that signs the APK of a release, and the package that installs them. A test names its own
# through the environment, which Nix reads only with --impure.
{ pkgs, inputs, ... }:
let
  given = name: other: if builtins.getEnv name != "" then builtins.getEnv name else other;
in
rec {
  # molt's push service, which tells every open Sickle of a release the moment that it is published.
  service = "https://updates.yakov.codes";
  listen = given "SICKLE_UPDATES" "${service}/listen/app.sickle";
  files = given "SICKLE_RELEASES" "https://github.com/purplenoodlesoop/sickle/releases/latest/download";
  key = given "SICKLE_UPDATE_KEY" "1ede863312ea6a8f957e45827725ea685b58f4fbe0089a6d476bf558b311d0e9";
  signer = given "SICKLE_SIGNER" "c58eaa123c379870afc96ea42d5eb5284739ff16f29c56dfb9734632893d9776";

  # What Android knows the app by, and a number instead of the one that a build has by itself.
  app = given "SICKLE_ID" "app.sickle";
  build = given "SICKLE_BUILD" "";

  molt = pkgs.runCommandLocal "molt-package" { } ''
    mkdir "$out"
    cd ${inputs.molt}
    cp -r pubspec.yaml LICENSE lib bin android macos "$out"
  '';
}
