{
  lib,
  inputs,
  rustPlatform,
  callPackage,
  runCommand,
  installShellFiles,
  pkg-config,
  aws-lc,
  versionCheckHook,
}: let
  src = inputs.mitos;

  grammars = callPackage "${src}/nix/grammars.nix" {};

  runtime = runCommand "mitos-runtime" {} ''
    cp -r --no-preserve=mode ${src}/runtime $out
    rm -rf $out/grammars
    ln -s ${grammars} $out/grammars
  '';
in
  rustPlatform.buildRustPackage (finalAttrs: {
    pname = "mitos";
    version = (lib.importTOML "${src}/Cargo.toml").workspace.package.version;
    inherit src;

    __structuredAttrs = true;
    strictDeps = true;

    cargoHash = "sha256-iLU+zt9gQXAp5uO/9/dCfE9FtiuAhIdrUgJguZYee7g=";

    nativeBuildInputs = [
      installShellFiles
      pkg-config
    ];
    buildInputs = [aws-lc];

    doCheck = false;

    env = {
      # build.rs otherwise fetches and compiles grammars, which fails in the sandbox.
      MITOS_DISABLE_AUTO_GRAMMAR_BUILD = "1";
      MITOS_DEFAULT_RUNTIME = "${runtime}";
      MITOS_NIX_BUILD_REV = src.rev;
    };

    postInstall = ''
      installShellCompletion contrib/completion/ms.{bash,fish,zsh}
      install -Dm644 contrib/Mitos.desktop -t $out/share/applications
      install -Dm644 book/theme/favicon.svg $out/share/icons/hicolor/scalable/apps/Mitos.svg
    '';

    nativeInstallCheckInputs = [versionCheckHook];
    doInstallCheck = true;

    passthru = {
      inherit grammars runtime;
    };

    meta = {
      description = "Fast and minimal modal text editor, forked from Helix";
      homepage = "https://github.com/mitos-editor/mitos";
      changelog = "https://github.com/mitos-editor/mitos/blob/v${finalAttrs.version}/CHANGELOG.md";
      license = lib.licenses.mpl20;
      mainProgram = "ms";
      platforms = lib.platforms.linux;
    };
  })
