# cerro 隐蔽模式（可逆）

通过 **`INFINITY_STEALTH_MODE`** 开关控制（**单一配置文件**，同时作用于产品包与 SELinux）。

## 开启 / 关闭（编译侧）

编辑 **`device/nubia/cerro/stealth/stealth_config.mk`**：

```makefile
INFINITY_STEALTH_MODE := true   # 隐蔽
INFINITY_STEALTH_MODE := false  # 常规
```

或在本目录执行：

```bash
./device/nubia/cerro/stealth/toggle_stealth.sh
```

然后 `breakfast cerro` + `mka bacon -j4`（32GB 内存勿用 `-j10`，易 OOM）。

## 隐蔽模式会做什么

| 层 | 项 | 行为 |
|----|-----|------|
| 产品 | `org.lineageos.android` | 空 stub，不暴露 Lineage 特性 |
| 产品 | **pihooks** | 不注入 |
| 产品 | LineageParts / Updater | 不打包 |
| 产品 | `BuildFlavor` | `PQ83A01-UN-user` |
| **PM** | `RiskAppHideUtils` | 第三方看不到 `org.lineageos.*` / `com.infinity.*` |
| **PM** | 排除列表 | InfinitySuite → **Lineage 隐藏排除列表** |
| **SELinux** | `stealth/sepolicy/` | 第三方 **不可读** 权限 XML、platform.jar、Lineage priv-app 路径等（借鉴 marble/HMA） |
| **Keybox / TEE** | SunOS 路径 | 仅 Java `KeyboxImitationHooks` + `config_certifiedKeybox` / InfinitySuite keybox XML；**无** keystore2 软模拟 |

## Keybox / 证明（SunOS 路径）

- **实现**：`KeyboxImitationHooks` + `KeyProviderManager`（与 SunOS 相同），证书链由 `KeyboxChainGenerator` 生成
- **默认 keybox**：`frameworks/base/core/res/values/infinity_config.xml` 的 `config_certifiedKeybox`
- **覆盖**：InfinitySuite → 伪装 → 选择 keybox XML（写入 `Settings.Secure.keybox_data`）
- **无** LineageParts「TEE 软模拟」、**无** `tee_soft_debug.rs`、**无** `persist.sys.nhoverride`

## 故意不删（避免系统崩）

- `org.lineageos.platform.jar`、`LineageSettingsProvider`
- 其余 `org.lineageos.*` 权限 XML（livedisplay / settings 等仍 **在盘上**，但第三方 **SELinux 读不到**）
- NubiaParts / GameSpace / AGC：仍安装，PM + hide_applist 隐藏包名

## 刷机后自测

```bash
# stealth 指纹
adb shell getprop ro.build.flavor
adb shell getprop persist.sys.pihooks_MODEL

# 第三方 App 内用 MT/文件管理器试读（应 Permission denied）：
# /product/etc/permissions/org.lineageos.livedisplay.xml
# /system/framework/org.lineageos.platform.jar

adb logcat -d | grep -i avc | tail -20
```

## 文件

- `stealth_config.mk` — **总开关**（产品 + BoardConfig sepolicy）
- `stealth.mk` — 产品侧拷贝/stub/包过滤
- `sepolicy/private/`、`sepolicy/vendor/` — 文件隐藏 SELinux
- `etc/stealth_hide_packages.txt`、`bin/apply_stealth_defaults.sh`
- `stubs/org.lineageos.android.xml`
