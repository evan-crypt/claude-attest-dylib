# ClaudeLCFix

A LiveContainer tweak for the Claude iOS app (`com.anthropic.claude`, build 1.261211.19)
whose login spinner never finishes.

## Why login hangs

Sign-in runs through Apple **App Attest** (`DCAppAttestService` → `SignInAttester` →
`/mcp/v2/bootstrap`). Under LiveContainer the attestation can't be produced for
Anthropic's real App ID, so the client waits/retries on it and the spinner never ends.

This tweak stubs `DCAppAttestService` so that step **fails immediately** instead of
blocking. It does **not** forge an attestation — it can't. So:

- If the server treats attest as best-effort, login should get through.
- If the server hard-requires a valid attestation, login will still fail — just
  faster, with an error instead of a hang. There is no client-side fix for that case.

## Try first (no tweak needed)

1. Update LiveContainer to the latest build.
2. In LiveContainer's per-app settings for Claude, enable the keychain/Mach-O fix
   options and keep the keychain group shared. A failed keychain write also causes a
   login loop.

If login still hangs, use the tweak.

## Build

Push to GitHub — `.github/workflows/build.yml` builds on a macOS runner and uploads
`ClaudeLCFix.dylib` as an artifact. Or locally with Theos: `make package FINALPACKAGE=1`.

## Install

Drop `ClaudeLCFix.dylib` into LiveContainer's tweak folder for the Claude app (or the
global tweaks folder), enable it for Claude, and relaunch. Watch the log for
`[ClaudeLCFix] App Attest neutralized`.

## If it still doesn't work

Note whether a web login sheet appears and completes before the hang, or whether it
spins with no sheet. No sheet → attest/bootstrap (what this targets). Sheet completes
then spins → the server is likely rejecting the unattested session, which no tweak fixes.
