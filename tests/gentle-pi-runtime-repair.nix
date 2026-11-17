{ flake, pkgs }:

let
  repair = pkgs.callPackage ../pkgs/gentle-pi-runtime-repair { };
  profiles = [
    "iperez@delta"
    "iperez@epsilon"
    "iperez@zeta"
    "iperez@pi"
  ];
  configFor = profile: flake.homeConfigurations.${profile}.config;
  launcherEnabled = profile: (configFor profile).programs.gentle-ai.providers.pi.launcher.enable;
  hasActivation = profile: (configFor profile).home.activation ? gentlePiRuntimeRepair;
  activationFor = profile: (configFor profile).home.activation.gentlePiRuntimeRepair;
  # The launcher installs gentle-pi from the store, so neither repaired path
  # exists and the activation must be absent. Without the launcher it must be
  # present, and the remaining assertions pin its exact shape.
  activationMatchesLauncher = profile: hasActivation profile == !(launcherEnabled profile);
  repairedProfiles = builtins.filter hasActivation profiles;
  hasDagAndRunWrapper = profile:
    let
      entry = activationFor profile;
    in
    entry.after == [ "gentleAiProvisionPackages" ]
    && pkgs.lib.hasInfix "run " entry.data
    && pkgs.lib.hasInfix "gentle-pi-runtime-repair" entry.data;
  hasCorrectPrefix = profile:
    let
      prefix = pkgs.lib.escapeShellArg "${flake.homeConfigurations.${profile}.config.home.homeDirectory}/.pi/agent/npm";
    in
    pkgs.lib.hasInfix "--prefix ${prefix}" (activationFor profile).data;
  # The git checkout is named after the repository Pi clones, not after the
  # package identity, and the repair treats a path that is not there as nothing
  # to do. Pinning it here is what turns a rename into a failed check instead of
  # a repair that quietly stops running.
  hasCorrectPackageDir = profile:
    let
      packageDir = pkgs.lib.escapeShellArg "${flake.homeConfigurations.${profile}.config.home.homeDirectory}/.pi/agent/git/github.com/Gentleman-Programming/gentle-shell";
    in
    pkgs.lib.hasInfix "--package-dir ${packageDir}" (activationFor profile).data;
in
assert builtins.all activationMatchesLauncher profiles
  || throw "gentle-pi runtime repair activation must exist exactly when the Pi launcher is disabled";
assert builtins.all hasDagAndRunWrapper repairedProfiles;
assert builtins.all hasCorrectPrefix repairedProfiles
  || throw "gentle-pi runtime repair activation wrong prefix: expected \${homeDirectory}/.pi/agent/npm for every profile without the Pi launcher";
assert builtins.all hasCorrectPackageDir repairedProfiles
  || throw "gentle-pi runtime repair activation wrong package dir: expected \${homeDirectory}/.pi/agent/git/github.com/Gentleman-Programming/gentle-shell for every profile without the Pi launcher";
{
  runtimeTest = ''
    ${pkgs.bash}/bin/bash ${./gentle-pi-runtime-repair.sh} ${repair}/bin/gentle-pi-runtime-repair
  '';
}
