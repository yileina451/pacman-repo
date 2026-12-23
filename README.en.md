# yileina Pacman Repository

[简体中文](README.md) | English

A personal Arch Linux pacman binary repository for packages that are not officially provided or that require custom repackaging.  
Packages are built automatically via GitHub Actions, and a pacman repository database is published so users can update through `pacman -Syu`.

## Usage

### One-line Setup (Recommended)

```bash
curl -fsSL https://raw.githubusercontent.com/yileina451/pacman-repo/main/install.sh | sudo sh
```

Sync and install:

```bash
sudo pacman -Syu
sudo pacman -S venera-next venerax
```

> GPG signature enforcement is currently not enabled, so `Optional TrustAll` is used. This section will be updated if signing is enabled.

## Included Packages

| Package | Upstream / Official Link | Repository Directory | Description |
| --- | --- | --- | --- |
| `venera-next` | [CyrilPeng/Venera-Next](https://github.com/CyrilPeng/Venera-Next) | `venera-next/` | Venera-Next comic reader (x86_64 official package repackaged; aarch64 via official AppImage) |
| `venerax` | [Kyosee/VeneraX](https://github.com/Kyosee/VeneraX) | `venerax/` | VeneraX enhanced comic reader (x86_64 official package repackaged; aarch64 via official AppImage) |
| `qingjian-fcitx5-git` | [qingjian-team/qingjian](https://github.com/qingjian-team/qingjian) / [qingjian.app](https://qingjian.app) | `青简-FCITX5-git/` | Qingjian input method for Linux/Fcitx5 (built from source) |
| `localai-launcher-bin` | [mudler/LocalAI](https://github.com/mudler/LocalAI) | `localai-launcher-bin/` | LocalAI desktop launcher (prebuilt Electron AppImage) |

## Requesting a Package

If you want a package to be included in this repository:

1. Open an Issue and provide:
   - Package name
   - Official project link
   - Whether an AUR package already exists
   - Why it should be included (no official Arch package / prebuilt / source build, etc.)
2. Or submit a Pull Request:
   - Add `package-name/PKGBUILD`
   - Make sure it builds successfully with `makepkg`
   - GitHub Actions will automatically build and update the repository database

## Repository Structure

```text
pacman-repo/
├── .github/
│   └── workflows/
│       └── build-repo.yml           # GitHub Actions: build, GPG-sign and publish the pacman repo
├── .gitignore                       # Ignore local build artifacts and sensitive files
├── install.sh                       # One-line setup script (fingerprint check, pacman.conf, sync & keyring)
├── venera-next/
│   └── PKGBUILD                     # Venera-Next comic reader
├── venerax/
│   └── PKGBUILD                     # VeneraX enhanced comic reader
├── qingjian-fcitx5-git/
│   └── PKGBUILD                     # Qingjian input method for Linux/Fcitx5 (source build)
├── localai-launcher-bin/
│   └── PKGBUILD                     # LocalAI desktop launcher
├── yileina-keyring/
│   ├── PKGBUILD                     # GPG keyring package for this repository
│   ├── yileina-keyring.install      # Runs pacman-key --populate yileina on install
│   └── yileina.gpg                  # Repository GPG public key (for download and fingerprint verification)
├── README.md                        # Chinese README
└── README.en.md                     # English README
```

Build artifacts are published under the `pacman-repo` Release tag, including:

- `yileina-repo.db` / `yileina-repo.db.sig`
- `yileina-repo.db.tar.gz` / `yileina-repo.db.tar.gz.sig`
- `*.pkg.tar.zst` and matching `*.pkg.tar.zst.sig` for each package

## Maintainer

- GitHub: [@yileina451](https://github.com/yileina451)
- Repository: [yileina451/Pacman-Repo](https://github.com/yileina451/Pacman-Repo)

## Notes

- This is a personal repository. Packages are provided as-is without long-term maintenance guarantees.
- Package contents follow their respective upstream projects and `PKGBUILD` files.
- Build artifacts are published under the `pacman-repo` Release tag.
