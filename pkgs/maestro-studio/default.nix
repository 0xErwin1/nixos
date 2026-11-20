{
  lib,
  fetchurl,
  appimageTools,
}:

let
  pname = "maestro-studio";
  version = "unstable-2026-11-18";

  src = fetchurl {
    url = "https://studio.maestro.dev/MaestroStudio.AppImage";
    hash = "sha256-GAI9tj79mKGTnI7p9ImY/2bOcx1KuFsoIACq2AZx/qk=";
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  meta = {
    description = "Visual desktop app for creating and debugging Maestro tests";
    homepage = "https://docs.maestro.dev/maestro-studio";
    license = lib.licenses.unfree;
    mainProgram = "maestro-studio";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
