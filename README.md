# Blue Whale Maid Normal Pet

正常比例版蓝发鲸鱼主题女仆 Codex 宠物。

## 一键安装

```bash
cd blue_whale_maid_pet2
./install.sh
```

脚本会把宠物安装到 `~/.codex/pets/blue-whale-maid-normal/`，自动选择该宠物，并把显示宽度设为当前客户端允许的最大值 `224px`。修改现有 `~/.codex/config.toml` 前会自动备份。

安装完成后，按 `⌘Q` 完全退出 ChatGPT/Codex，再重新打开。

## 安装选项

```bash
./install.sh --size 160
./install.sh --no-select
./install.sh --help
```

- `--size`：显示宽度，可选 `80-224`，默认 `224`。
- `--no-select`：只安装宠物文件，不修改 Codex 配置。

## 文件说明

- `pet.json`：Codex v2 宠物清单。
- `spritesheet.png`：Codex 实际使用的 `1536 × 2288` RGBA 动画图集。
- `codex-config.toml.example`：当前选择项和最大显示尺寸示例。
- `blue-whale-maid-normal-proportions-final.png`：保留的原始命名素材，与 `spritesheet.png` 内容一致。
- `install.sh`：安装、选择宠物并备份配置。

## 手动安装

```bash
mkdir -p ~/.codex/pets/blue-whale-maid-normal
cp pet.json spritesheet.png ~/.codex/pets/blue-whale-maid-normal/
```

然后把 `codex-config.toml.example` 中的两项合并到 `~/.codex/config.toml` 的 `[desktop]` 段落。
