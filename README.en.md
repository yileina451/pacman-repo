# yileina Pacman Repository

[简体中文](README.md) | English

A personal Arch Linux pacman binary repository for packages that are not officially provided or that require custom repackaging.  
Packages are built automatically via GitHub Actions, and a pacman repository database is published so users can update through `pacman -Syu`.

## Usage

Add the following to the end of `/etc/pacman.conf`:

```ini
[yileina-repo]
SigLevel = Optional TrustAll
Server = https://github.com/yileina451/Pacman-Repo/releases/download/pacman-repo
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
Pacman-Repo/
├── .github/workflows/build-repo.yml   # Automated build and pacman repo publishing
├── venera-next/PKGBUILD
├── venerax/PKGBUILD
├── 青简-FCITX5-git/PKGBUILD
├── localai-launcher-bin/PKGBUILD
└── README.md / README.en.md
```

## Maintainer

- GitHub: [@yileina451](https://github.com/yileina451)
- Repository: [yileina451/Pacman-Repo](https://github.com/yileina451/Pacman-Repo)

## Notes

- This is a personal repository. Packages are provided as-is without long-term maintenance guarantees.
- Package contents follow their respective upstream projects and `PKGBUILD` files.
- Build artifacts are published under the `pacman-repo` Release tag.
