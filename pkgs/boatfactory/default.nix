{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  versionCheckHook,
}:
let
  platform =
    {
      aarch64-darwin = "darwin-arm64";
      x86_64-darwin = "darwin-amd64";
      aarch64-linux = "linux-arm64";
      x86_64-linux = "linux-amd64";
    }
    .${stdenv.hostPlatform.system}
      or (throw "boatfactory: unsupported system ${stdenv.hostPlatform.system}");

  hash =
    {
      aarch64-darwin = "sha256-0ID2efOHr0ggscQRsTSgCumVhlh93dfRcukRW0MuMhI=";
      x86_64-darwin = "sha256-ccWfIlfzLvO+ejuyEqzBkMFl2sgBmmBzOv39PP7gY4c=";
      aarch64-linux = "sha256-wJEqOxU7h/DMPGjl7V4qtNQ4IS316tma7PMxEHuKsKM=";
      x86_64-linux = "sha256-NQ8MfCBuE6o6gk7yVuaytQ8LFKv6/Nucw6mMKZZ+sp8=";
    }
    .${stdenv.hostPlatform.system}
      or (throw "boatfactory: unsupported system ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "boatfactory";
  version = "12.5.1";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://github.com/zozo123/boat-factory/releases/download/v${finalAttrs.version}/boatfactory-${platform}";
    inherit hash;
  };

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];

  dontUnpack = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/bin/boatfactory
    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "CLI that runs coding tasks in disposable Boat sandboxes";
    homepage = "https://github.com/zozo123/boat-factory";
    changelog = "https://github.com/zozo123/boat-factory/blob/main/CHANGELOG.md";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    mainProgram = "boatfactory";
    platforms = [
      "aarch64-darwin"
      "x86_64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
  };
})
