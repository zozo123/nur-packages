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
      aarch64-darwin = "sha256-MXRFrMiVnBds3dUqWEuFXtzjOQMoRAkiGTj/q2ovius=";
      x86_64-darwin = "sha256-o2IAMapr6W+46+Pu8McwkqVZiXbq0r3Ylp0aYiGVeWY=";
      aarch64-linux = "sha256-+DZAKrroaO8/DFKAaLsSr2K8D0udg6PCURkx52oIq0c=";
      x86_64-linux = "sha256-llNFAXrDLSA5iXS6g8SbQ+U1StA0Wa5DgSCYiRXY7Tw=";
    }
    .${stdenv.hostPlatform.system}
      or (throw "boatfactory: unsupported system ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "boatfactory";
  version = "12.6.1";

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
