{ pkgs }:

let
  inherit (pkgs)
    lib
    stdenvNoCC
    fetchurl
    makeWrapper
    nodejs
    ;

  pname = "ccstatusline";
  version = "2.2.34";
in
stdenvNoCC.mkDerivation {
  inherit pname version;

  src = fetchurl {
    url = "https://registry.npmjs.org/ccstatusline/-/ccstatusline-${version}.tgz";
    hash = "sha256-QFLRn4cDd34K01TxejG6dGa4j8ub8smSllqn401f34E=";
  };

  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall

    # Since 2.2.2x the entry point imports hashed chunk files beside it.
    mkdir -p "$out/lib/ccstatusline"
    cp -r dist/. "$out/lib/ccstatusline/"

    makeWrapper "${nodejs}/bin/node" "$out/bin/ccstatusline" \
      --add-flags "$out/lib/ccstatusline/ccstatusline.js"

    runHook postInstall
  '';

  meta = with lib; {
    description = "Status line formatter for Claude Code (bundled npm release)";
    homepage = "https://github.com/sirmalloc/ccstatusline";
    license = licenses.mit;
    mainProgram = "ccstatusline";
    platforms = platforms.linux;
  };
}
