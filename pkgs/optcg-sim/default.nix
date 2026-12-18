{
  lib,
  stdenv,
  fetchzip,
  copyDesktopItems,
  makeDesktopItem,
  bash,
  steam-run,
}:

stdenv.mkDerivation rec {
  pname = "optcg-sim";
  version = "1.30d";

  # Dropbox mirror from https://optcgsim.com: it lags behind the Google Drive
  # release, but Drive keeps hitting its download quota (and the file id
  # changes every release).
  src = fetchzip {
    url = "https://www.dropbox.com/scl/fi/zp0xrzkw555584s2b4kq0/1.30d_Linux.zip?rlkey=rprlvcm4x7pjgqht5a1ia0x8y&st=lm8h1cpo&dl=1";
    hash = "sha256-oMIiDVmoAFdzFEIC74H4Mb8b3fY4jpigQnu3U/uOVFA=";
    extension = "zip";
    stripRoot = true;
  };

  nativeBuildInputs = [ copyDesktopItems ];

  desktopItems = [
    (makeDesktopItem {
      name = "optcg-sim";
      desktopName = "OPTCG Sim";
      exec = "optcg-sim";
      icon = "optcg-sim";
      categories = [ "Game" ];
    })
  ];

  installPhase = ''
    runHook preInstall

    install -d $out/opt/OPTCGSim
    cp -a ./* $out/opt/OPTCGSim/
    chmod +x $out/opt/OPTCGSim/OPTCGSim.x86_64

    install -d $out/libexec
    substitute ${./optcg-sim-run.in} $out/libexec/optcg-sim-run \
      --subst-var-by bash ${bash} \
      --subst-var-by steamrun ${steam-run}/bin/steam-run \
      --subst-var-by version ${version} \
      --subst-var-by out $out
    chmod +x $out/libexec/optcg-sim-run

    install -d $out/bin
    ln -s $out/libexec/optcg-sim-run $out/bin/optcg-sim

    install -Dm644 OPTCGSim_Data/Resources/UnityPlayer.png \
      $out/share/icons/hicolor/256x256/apps/optcg-sim.png

    runHook postInstall
  '';

  meta = {
    description = "One Piece TCG Simulator";
    homepage = "https://optcgsim.com";
    license = lib.licenses.unfreeRedistributable;
    platforms = [ "x86_64-linux" ];
    mainProgram = "optcg-sim";
  };
}
