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
      aarch64-darwin = "sha256-b7+tmAZHsbnmkLiX+judtWcF2KwXRiO7vTM36IoK3sw=";
      x86_64-darwin = "sha256-OpdoSGW9o661PKNps/4lht7lMk+t6e/oRqMk3YHaFgc=";
      aarch64-linux = "sha256-oIgaFrdAMigjbgk4HqOCnbzmj8J2j7ZRAcKfwYPDp1A=";
      x86_64-linux = "sha256-jzVW7j5DcCz95mrUzgSWXevQUFtkJ3niKFV3jZ6IgIU=";
    }
    .${stdenv.hostPlatform.system}
      or (throw "boatfactory: unsupported system ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "boatfactory";
  version = "12.6.0";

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
