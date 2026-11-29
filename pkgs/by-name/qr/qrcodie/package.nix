{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeDesktopItem,
  makeWrapper,
  nix-update-script,
  pkg-config,
  SDL2,
  libv4l,
  networkmanager,
}:

let
  desktopItem = makeDesktopItem {
    name = "qrcodie";
    desktopName = "qrcodie";
    genericName = "Wi-Fi QR scanner";
    comment = "Point a webcam at a Wi-Fi QR code - the laptop joins the network";
    exec = "qrcodie";
    icon = "qrcodie";
    categories = [
      "Utility"
      "Network"
    ];
    keywords = [
      "qr"
      "wifi"
      "scanner"
      "webcam"
    ];
  };
in

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "qrcodie";
  version = "0.5.5";

  src = fetchFromGitHub {
    owner = "jcbevns";
    repo = "qrcodie";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9DRCrMv+5D5xy0B4GKhEB+xPVoqzefK46CiM8nltojY=";
  };

  cargoHash = "sha256-5InwqP4SfxK2CyNWMt9PJNIZGt79IUC6L3OiJrNd2ew=";

  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];

  buildInputs = [
    SDL2
    libv4l
  ];

  strictDeps = true;

  postInstall = ''
    install -Dm644 ${finalAttrs.src}/assets/qrcodie.svg \
      $out/share/icons/hicolor/scalable/apps/qrcodie.svg
    install -Dm644 ${desktopItem}/share/applications/qrcodie.desktop \
      $out/share/applications/qrcodie.desktop
  '';

  # the binary shells out to nmcli, which is not otherwise guaranteed to be
  # on PATH (e.g. on non-NixOS systems with NetworkManager from the distro)
  postFixup = ''
    wrapProgram $out/bin/qrcodie \
      --prefix PATH : ${lib.makeBinPath [ networkmanager ]}
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Scan Wi-Fi QR codes with a webcam and connect via NetworkManager";
    longDescription = ''
      qrcodie turns a webcam into a Wi-Fi QR scanner. Point it at the
      "share Wi-Fi" code on an Android phone and it decodes the credentials,
      asks for confirmation in its own window and connects using nmcli.

      Non-Wi-Fi codes (URLs, text, 1D barcodes) are offered for copying to
      the clipboard instead.
    '';
    homepage = "https://github.com/jcbevns/qrcodie";
    license = lib.licenses.gpl3Plus;
    maintainers = [ lib.maintainers.jcbevns ];
    mainProgram = "qrcodie";
    platforms = lib.platforms.linux;
  };
})
