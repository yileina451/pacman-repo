# yileina Pacman Repository

简体中文 | [English](README.en.md)

个人维护的 Arch Linux pacman 二进制软件源仓库，用于分发官方仓库未提供、或自建/重打包的软件包。  
本仓库通过 GitHub Actions 自动构建并生成 pacman 仓库数据库，支持 `pacman -Syu` 跟随系统更新。

## 快速使用

### 一键配置（推荐）

```bash
curl -fsSL https://yileina451.github.io/pacman-repo/install.sh | sudo sh
```

同步数据库并安装：

```bash
sudo pacman -Syu
sudo pacman -S venera-next venerax
```

> 目前仓库暂未启用 GPG 强制校验，因此使用 `Optional TrustAll`。启用签名后会更新此处配置。

## 收录软件包

| 包名 | 官方项目 / 上游链接 | 仓库内目录 | 说明 |
| --- | --- | --- | --- |
| `venera-next` | [CyrilPeng/Venera-Next](https://github.com/CyrilPeng/Venera-Next) | `venera-next/` | Venera-Next 漫画阅读器（x86_64 官方包重打包，aarch64 使用官方 AppImage） |
| `venerax` | [Kyosee/VeneraX](https://github.com/Kyosee/VeneraX) | `venerax/` | VeneraX 增强版漫画阅读器（x86_64 官方包重打包，aarch64 使用官方 AppImage） |
| `qingjian-fcitx5-git` | [qingjian-team/qingjian](https://github.com/qingjian-team/qingjian) / [qingjian.app](https://qingjian.app) | `青简-FCITX5-git/` | 青简输入法 Linux/Fcitx5 源码构建版 |
| `localai-launcher-bin` | [mudler/LocalAI](https://github.com/mudler/LocalAI) | `localai-launcher-bin/` | LocalAI 桌面启动器（Electron 预构建 AppImage） |

## 申请收录新包

如果你希望将某个官方仓库未提供、或需要特殊打包的软件收录到此仓库，欢迎提交申请：

1. 在 GitHub 提 Issue，说明：
   - 软件名称
   - 官方项目链接
   - 当前是否已有 AUR 包
   - 为什么需要收录（官方未提供 Arch 包 / 预构建 / 源码构建需求等）
2. 或直接提交 Pull Request：
   - 新建 `包名/PKGBUILD`
   - 确保可以 `makepkg` 构建通过
   - 提交后 Actions 会自动构建并更新仓库数据库

## 项目结构

```text
pacman-repo/
├── .github/
│   └── workflows/
│       └── build-repo.yml           # GitHub Actions：自动构建、GPG 签名并发布 pacman 仓库
├── .gitignore                       # 忽略本地构建产物和敏感文件
├── install.sh                       # 一键配置脚本（校验公钥指纹、写入 pacman.conf、同步并安装 keyring）
├── venera-next/
│   └── PKGBUILD                     # Venera-Next 漫画阅读器
├── venerax/
│   └── PKGBUILD                     # VeneraX 增强版漫画阅读器
├── qingjian-fcitx5-git/
│   └── PKGBUILD                     # 青简输入法 Linux/Fcitx5 源码构建版
├── localai-launcher-bin/
│   └── PKGBUILD                     # LocalAI 桌面启动器
├── yileina-keyring/
│   ├── PKGBUILD                     # 仓库公钥 keyring 包
│   ├── yileina-keyring.install      # 安装后自动执行 pacman-key --populate yileina
│   └── yileina.gpg                  # 仓库 GPG 公钥（供用户下载与校验指纹）
├── README.md                        # 中文说明文档
└── README.en.md                     # English README
```

构建产物发布在 Releases 的 `pacman-repo` 标签下，包含：

- `yileina-repo.db` / `yileina-repo.db.sig`
- `yileina-repo.db.tar.gz` / `yileina-repo.db.tar.gz.sig`
- 各软件包的 `*.pkg.tar.zst` 及对应 `*.pkg.tar.zst.sig`

## 维护者

- GitHub: [@yileina451](https://github.com/yileina451)
- 仓库: [yileina451/Pacman-Repo](https://github.com/yileina451/Pacman-Repo)

## 说明

- 本仓库为个人维护源，不保证软件包质量或长期维护，请自行评估使用风险。
- 包内容来源以各上游项目和对应 `PKGBUILD` 为准。
- 构建产物发布在 Releases 的 `pacman-repo` 标签下。
