{
  lib,
  runCommand,
  version,
  tarballs,
}:

runCommand "installer-script" { } ''
  mkdir -p $out/nix-support

  substitute ${./install.in} $out/install \
    ${
      lib.concatMapStrings (
        tarball:
        let
          inherit (tarball.stdenv.hostPlatform) system;
        in
        ''
          --replace-fail '@tarballHash_${system}@' $(sha256sum -b ${tarball}/*.tar.xz | cut -c1-64) \
        ''
      ) tarballs
    } --replace-fail '@nixVersion@' ${version}

  echo "file installer $out/install" >> $out/nix-support/hydra-build-products
''
