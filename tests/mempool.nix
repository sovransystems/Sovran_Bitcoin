# Mempool must never run on a Node.js 26 release affected by CVE-2026-143945
# (fixed in 26.15.1). The host's nixpkgs decides which versions are available.
{ nixpkgs, overlay, system ? "x86_64-linux" }:

let
  lib = nixpkgs.lib;
  pkgs = import nixpkgs {
    inherit system;
    overlays = [ overlay ];
  };
  inherit (pkgs.sovran-bitcoin) mempool-backend;

  isSafe = node:
    lib.versionOlder node.version "26" || lib.versionAtLeast node.version "26.15.1";

  # Simulate other host nixpkgs versions without building Node.js.
  runtimeWith = version:
    let fake = node: node.overrideAttrs (_: { inherit version; __intentionallyOverridingVersion = true; });
    in (pkgs.extend (final: prev: {
      nodejs_26 = fake prev.nodejs_26;
      nodejs-slim_26 = fake prev.nodejs-slim_26;
    })).sovran-bitcoin.mempool-backend.nodejsRuntime.version;
in
assert lib.assertMsg (isSafe mempool-backend.nodejs && isSafe mempool-backend.nodejsRuntime)
  "Mempool must not use a Node.js affected by CVE-2026-143945";
assert lib.assertMsg (lib.versions.major (runtimeWith "26.15.0") == "24")
  "Mempool must fall back to Node.js 24 when Node.js 26 is older than 26.15.1";
assert lib.assertMsg (runtimeWith "26.15.1" == "26.15.1")
  "Mempool must use Node.js 26 once it is fixed";
pkgs.runCommand "sovran-bitcoin-mempool" { } ''
  # The launcher must use the runtime checked above.
  grep -Fq '${mempool-backend.nodejsRuntime}/bin/node' ${mempool-backend}/bin/mempool-backend
  echo ok > "$out"
''
