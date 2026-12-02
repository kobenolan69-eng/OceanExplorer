# Pelagic — Deep Ocean Explorer

An iPhone game about descending alone into the deep ocean in a bathysphere.
Choose when to descend in fixed vertical steps, manage your slowly depleting
oxygen, scan unusual life and wreckage for research credits, and upgrade your
oxygen reserve, sonar, and pressure hull between expeditions. Your discoveries
and equipment persist on the device.

## Build an unsigned iOS IPA

The shared `OceanExplorer` Xcode scheme targets iOS 17 and later. On a Mac with
Xcode 16.1 installed, run the repository's **Build iOS IPA** GitHub Actions
workflow (manually with `workflow_dispatch`, or by pushing to `main`). It
archives the app without code signing and uploads
`OceanExplorer-unsigned.ipa` as the `OceanExplorer-IPA` workflow artifact.

The IPA is unsigned and must be signed with a suitable certificate/profile
before installation on a typical iPhone.
