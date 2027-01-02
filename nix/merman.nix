# ============================================================================
# merman - Mermaid の図を画像にする CLI (ブラウザ不要)
# ============================================================================
# nixpkgs 未収録。作者の flake はソースからビルドするため時間とメモリを使う。
# ここでは GitHub Releases のビルド済みバイナリを取得する。
#
# 更新手順: version を上げ、リリースにある merman-cli-<target>.tar.xz.sha256 の
# 値で hashes を書き換える。
# ============================================================================
{ lib
, stdenv
, fetchurl
, autoPatchelfHook
, ipaexfont
, writeShellScript
}:

let
  version = "0.14.0";

  targets = {
    aarch64-darwin = "aarch64-apple-darwin";
    x86_64-darwin = "x86_64-apple-darwin";
    aarch64-linux = "aarch64-unknown-linux-gnu";
    x86_64-linux = "x86_64-unknown-linux-gnu";
  };
  hashes = {
    aarch64-darwin = "871eb16d3d347c09aeaa5b9151659e466c5a86dbd60f5bc1a68d5df39d0732c2";
    x86_64-darwin = "ec8a870729e24f97d04b714c135dc552a1983358a5a9bbcf7e5567d000da3b8f";
    aarch64-linux = "695a8c36faf4565e9059df8dd3a5885124c471ad9b9e757cdaa1bcb3cc9d99c8";
    x86_64-linux = "5f53c75e1db9dbccaf7ea539dd635ec4617119b2bf193c26b4b8b9c565d8991a";
  };
  system = stdenv.hostPlatform.system;

  # 画面のない Linux にはフォントがなく、図を作れない。merman はリンクの
  # フォントを読まないため、~/.local/share/fonts ではなく引数で直接渡す。
  linuxWrapper = writeShellScript "merman-cli" ''
    bin="$(dirname "$(readlink -f "$0")")/../libexec/merman-cli"
    if [ "$1" = mmdc ]; then
      shift
      exec "$bin" mmdc --font-dir ${ipaexfont}/share/fonts/truetype "$@"
    fi
    exec "$bin" "$@"
  '';
in
stdenv.mkDerivation {
  pname = "merman-cli";
  inherit version;

  src = fetchurl {
    url = "https://github.com/Latias94/merman/releases/download/v${version}/merman-cli-${targets.${system}}.tar.xz";
    sha256 = hashes.${system};
  };

  # Linux ではバイナリの参照先を Nix のライブラリに書き換える。
  nativeBuildInputs = lib.optionals stdenv.isLinux [ autoPatchelfHook ];
  buildInputs = lib.optionals stdenv.isLinux [ stdenv.cc.cc.lib ];

  dontStrip = true;

  installPhase = ''
    runHook preInstall
  '' + (if stdenv.isLinux then ''
    install -Dm755 merman-cli "$out/libexec/merman-cli"
    install -Dm755 ${linuxWrapper} "$out/bin/merman-cli"
  '' else ''
    install -Dm755 merman-cli "$out/bin/merman-cli"
  '') + ''
    runHook postInstall
  '';

  meta = {
    description = "Mermaid.js, but headless, in Rust";
    homepage = "https://github.com/Latias94/merman";
    license = with lib.licenses; [ mit asl20 ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames targets;
    mainProgram = "merman-cli";
  };
}
