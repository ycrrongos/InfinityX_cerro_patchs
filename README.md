# InfinityX cerro 定制补丁（rong）

努比亚 Z60 Ultra（`cerro`）上 [InfinityX](https://github.com/InfinityXOS) 3.11 的本地功能改动，以 **git patch + 新增文件** 形式保存，便于 `repo sync` 后恢复。

**设备**：Nubia Z60 Ultra (`cerro`)  
**维护者**：rong  
**基线**：InfinityX 3.11（Lineage 21 / Android 15）

## 目录结构

| 路径 | 说明 |
|------|------|
| `patches/*.patch` | 各子仓 `git diff`（已跟踪文件的修改/删除） |
| `files/<repo>/...` | 各子仓未跟踪的新增文件 |
| `MANIFEST.txt` | 备份清单与 `git status` 快照 |
| `apply_after_repo_sync.sh` | sync 后一键恢复 |
| `create_backup.sh` | 从源码树重新导出 patch |

## 快速使用

```bash
# 1. 克隆补丁仓（可放在任意目录）
git clone https://github.com/ycrrongos/InfinityX_cerro_patchs.git ~/InfinityX_cerro_patchs

# 2. 在 InfinityX 源码根目录 repo sync
cd ~/InfinityX_cerro_src
repo sync -c --no-tags -j$(nproc)

# 3. 恢复改动（指定源码根目录）
~/InfinityX_cerro_patchs/apply_after_repo_sync.sh ~/InfinityX_cerro_src
# 或: INFINITYX_SRC=~/InfinityX_cerro_src ~/InfinityX_cerro_patchs/apply_after_repo_sync.sh
```

## 已覆盖的子仓（16 个）

- `device/nubia/cerro` — 维护者、thermal、stealth、AGC 配置、init
- `device/nubia/sm8650-common` — 删旧 parts、RRO、sepolicy
- `frameworks/base` — keybox、hide list、Doze、QQ 兼容、SystemUI 等
- `packages/apps/GameSpace` — 超级破坏神 / AlphaPowerProfile
- `packages/apps/NubiaParts` — 侧滑块
- `packages/apps/InfinitySuite` — 息屏、伪装、hide exempt
- `packages/apps/Settings` / `Launcher3` / `LineageParts`
- `build/soong` — gen_build_prop（maintainer、pihooks）
- `bionic` — 属性隐藏相关
- `system/security` — keystore2
- `lineage-sdk` / `packages/modules/adb` / `device/lineage/sepolicy` / `vendor/infinity`

## 未包含的大文件

- `AGC8.7.250.apk`（约 233MB）需自行放到源码树根目录
- 编译产物 `out/`、`_rom_backup/` 不在此仓

## 验证

```bash
grep INFINITY_MAINTAINER device/nubia/cerro/lineage_cerro.mk
test -f device/nubia/cerro/stealth/stealth.mk && echo stealth OK
test -f AGC8.7.250.apk && echo AGC OK

source build/envsetup.sh && breakfast cerro
```

若某个 patch 冲突，到对应 `patches/*.patch` 手动 `git apply --3way` 或按 `MANIFEST.txt` 手改。
