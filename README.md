# Arch desktop dotfiles

Hyprland・Nucleus Shellと、白いすりガラス＋Catppuccin Latteの設定です。

## 配置先

| リポジトリ内 | 配置先 |
| --- | --- |
| `.zshrc` | `~/.zshrc` |
| `zsh/` | `~/.config/zsh/`（既存のファイルと共存） |
| `hypr/` | `~/.config/hypr/` |
| `foot/` | `~/.config/foot/` |
| `zed/settings.json` | `~/.config/zed/settings.json` |
| `starship.toml` | `~/.config/starship.toml` |
| `starship/context.py` | `~/.config/starship/context.py` |
| `rofi/` | `~/.config/rofi/` |
| `gtk-3.0/` | `~/.config/gtk-3.0/` |
| `sddm/latte-glass/` | `/usr/share/sddm/themes/latte-glass/`（[配置手順](sddm/README.md)） |
| `power/tlp/90-desktop-balanced.conf` | `/etc/tlp.d/90-desktop-balanced.conf`（[電源設定](power/README.md)） |
| `libinput-gestures.conf` | `~/.config/libinput-gestures.conf` |
| `local-bin/foot-workspace-glass` | `~/.local/bin/foot-workspace-glass` |
| `pear/themes/` | `~/.config/YouTube Music/themes/` |
| `quickshell/nucleus-shell/` | `~/.config/quickshell/nucleus-shell/` に上書きする変更部分 |

既存ファイルは配置前にバックアップしてください。

## 外観

- foot・Zed・Pear: 白32%の背景と、公式Catppuccin Latteの文字色。加えて `hypr/foot-adaptive-glass.lua` と `foot-workspace-glass` により、`foot`・`Luma Music`・`Zed` はワークスペース壁紙の輝度に応じてダークスモークガラスとホワイトガラスを自動切り替えします。
- foot: フォントサイズ20、マウススクロール倍率9.0。`Ctrl+Shift+T` で手動の明暗切り替えも可能。ドロップダウン端末は従来の配色を維持。
- fastfetch: 端末の標準前景／ANSIパレットに追従する配色。
- Starship: Latte Powerline。フォルダー・プロジェクト・言語の記号、Git差分、実行時間、ジョブ・終了状態を表示。Git操作状態は非表示。
- Rofi: Super+Rはアイコングリッド、3本指下スワイプはSpotlight風の一覧。検索欄のラベルやモードタブは非表示、起動履歴順を使用。
- Thunar: GTKの背景だけを透過し、文字とアイコンは不透明。白32%を基調にファイル一覧を少し白くし、選択色はラベンダー。
- Nucleus: 上部バーと左右パネルを白60%のすりガラスに。左パネルのタブはOverview・Codex・背景。
- OSD: 音量・ミュート・明るさを画面下中央の320×76pxのガラス風パネルに表示。Lavenderの細いゲージを使い、最終操作から1.8秒で消えます。
- Hyprlock・SDDM: FHDの専用背景とLatte配色、左側の白いガラス風カード。ユーザー名は通常表示しません。

GTKテーマは `catppuccin-latte-lavender-standard+default`、アイコンは `Papirus-Light` を使用しています。
ZedにはCatppuccin拡張、端末にはNerd Font対応フォント、プロンプトにはStarshipが必要です。

## 端末の操作

- `Ctrl+Shift+Z` / `Ctrl+Shift+X` で前／次のプロンプトへ移動。
- `Ctrl+Shift+G` で直前のコマンド出力を別のfootウィンドウの `less` に開く。`/` で検索、`q` で閉じる。
- zshの `Ctrl+R` でプロジェクト優先の履歴検索。Enterは入力欄への挿入。Python 3とfzfが必要。

Gitリポジトリ内ではそのルートを、Git管理外では現在のディレクトリを優先します。
実行場所と終了コードは `${XDG_STATE_HOME:-~/.local/state}/terminal-workflow/history.sqlite3` に保存します。
導入前の履歴も検索できます。行頭にスペースを入れたコマンドは履歴から除外します。
footのキー設定は新しく開いたウィンドウで読み込まれます。

## PearとNucleusの設定断片

`pear/config.fragment.json` は `~/.config/YouTube Music/config.json` に、
`nucleus-shell/style.fragment.json` は `~/.config/nucleus-shell/config/configuration.json` に
**オブジェクトのキー単位でマージ**します。設定ファイル全体を置き換えるものではありません。
Pearにマージする際は `options.themes` の `~` をホームディレクトリの絶対パスに置き換えてください。
Pearのテーマは再起動時に読み込まれます。

NucleusのQMLは、利用中のdesktop-tools版（BuildInfoのupstreamCommitは
`8d214d5292df863da42a9e4a5f28a9e355f3379d`）への変更部分です。
単独では起動できません。既存のNucleusインストールに対応するファイルを配置してください。
認証情報・起動履歴・キャッシュ・アプリのセッションデータは保存していません。

OSDは `nucleus-shell/style.fragment.json` の `overlays` で有効化します。
共有の `Overlays.qml` と `GlassOsd.qml` を配置し、Hyprlandの `glass-nucleus-osd` ルールで
ブラーを適用します。音量変更はPipeWire経由で検出し、明るさキーは変更後に
`qs -c nucleus-shell ipc call osd brightness` を呼んでハードウェアの実値を表示します。
右パネルからの明るさ変更にも対応しています。

Hyprlandの詳細は [hypr/README.md](hypr/README.md)、明暗切り替えは
[theme-switch/README.md](theme-switch/README.md) を参照してください。
