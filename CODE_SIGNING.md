# Code signing policy · Chính sách ký số

**Status:** LAWindows is not code-signed yet. An application to [SignPath Foundation](https://signpath.org) is being prepared. This page describes how releases will be signed once it is approved.

**Trạng thái:** LAWindows chưa được ký số, đang chuẩn bị hồ sơ gửi SignPath Foundation. Trang này mô tả cách ký các bản phát hành sau khi được duyệt.

## Team roles · Vai trò

| Role | Members |
|---|---|
| Authors (committers) and reviewers | [ngank491](https://github.com/ngank491) |
| Approvers | [ngank491](https://github.com/ngank491) |

Changes from anyone else are reviewed by a member before they are merged. Every signing request is approved by hand.

## Build · Dựng bản phát hành

- Releases are built only by [GitHub Actions](.github/workflows/release.yml) on GitHub-hosted runners, from the source in the `main` branch.
- `LAWindows.exe` and `LAWindows.Core.*.dll` are the only binaries built and signed. Both are compiled from this repository: [src/Launcher.cs](src/Launcher.cs) and [lib/Core.cs](lib/Core.cs).
- Each release includes `SHA256SUMS.txt`, and the self-updater refuses a download whose hash does not match.

## Behaviour · Cách phần mềm hoạt động

- **System changes:** LAWindows changes Windows settings only after the user chooses an action, and backs up registry values it changes. See [Safety](README.en.md#safety).
- **Uninstall:** Windows Settings › Apps › LAWindows, or About › Uninstall in the app.
- **Privacy:** see the [privacy policy](PRIVACY.md).
