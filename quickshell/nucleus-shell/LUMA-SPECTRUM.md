# Luma専用の上部バー・ビジュアライザー

`services/LumaSpectrum.qml`と`modules/interface/bar/content/SpectrumBars.qml`をNucleusへ配置する。`BarContent.qml`の中央の日時の左右に`SpectrumBars`を一つずつ置き、左側だけ`mirrored: true`にする。左右同じ幅で伸縮するため日時は画面中央を保つ。

解析実行ファイルは`~/.local/lib/luma-spectrum/luma-spectrum`。ソースは別リポジトリ `luma-music` 内の `visualizer/` にあり、`cargo build --release --locked --manifest-path visualizer/Cargo.toml` でビルドする。同リポジトリの `scripts/install-spectrum.py` でバイナリとここにあるQMLを配置できる。

LumaのMPRIS再生状態に合わせてRustFFTの解析部を起動・停止し、LumaのPIDの音声だけを取得する。CAVA・マイク取得・システム全体の録音・追加のウィンドウは使わない。停止中は解析プロセスも更新タイマーも動かさない。アニメーション無効時も表示を止める。

左右各48バンドの `Canvas` 波形表示（`LumaSpectrum.qml` の `bandCount: 48`、`SpectrumBars.qml` のリニアグラデーション＋1pxピークホールドキャップ、および幅を広げた `FrostIsland.qml` のウィング）。時計の操作領域とカレンダーは変更しない。

2026-10-26、視認性を上げるため各側の幅を62→109px、棒の太さを2→4px、最大高さを17.5→30pxへ拡大した（フォント倍率1.0時）。色の不透明度を上げ、弱い入力でも高さの変化が分かりやすい表示カーブに調整した。

同日、感度を音楽に追従する自動補正へ変更。Rust側で強弱を保った0〜1の値を生成し、QMLは高さへ直線的に反映する。表示補間は75→35msに短縮し、解析と描画の二重の平滑化で拍が埋もれないようにした。

状態確認：`quickshell -c nucleus-shell ipc call lumaSpectrum status`。検証結果と音声取得の詳細は `luma-music` リポジトリ内の `docs/spectrum.md` を参照。
