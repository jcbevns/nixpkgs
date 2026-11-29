{
  lib,
  rustPlatform,
  fetchFromGitHub,
  nix-update-script,
  pkg-config,
  SDL2,
  libv4l,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "qrcodie";
  version = "0.5.3";

  src = fetchFromGitHub {
    owner = "jcbevns";
    repo = "qrcodie";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
  };

  cargoHash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    SDL2
    libv4l
  ];

  strictDeps = true;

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