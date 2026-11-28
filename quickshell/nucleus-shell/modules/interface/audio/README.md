# 音量ミキサー

上部バーの音量表示をクリックして開く。アプリごとの音量・ミュートと、全体のデフォルト出力デバイスを操作する。バー上のスクロールは従来どおり全体の音量調整。閉じるボタン・Esc・パネル外クリックで終了する。

- 白いすりガラス、Latteの文字色とアクセント、細い音量スライダー。
- PipeWireの再生アプリを自動検出し、同じapplication.id（なければアプリ名）の音声をまとめる。グループ操作はそのアプリの全再生音声に適用する。
- 音量は0〜100%。音量操作で対象のミュートを解除する。
- 出力選択はシステムのデフォルト出力に適用する。個別アプリが固定している出力先の指定は、そのアプリの設定に従う。
- デバイス・アプリの追加／削除に追従。出力がない場合は全体の操作を無効化する。再生アプリがない場合は説明を表示する。
- 開いた画面だけにPanelWindowを生成する。PipeWireの再生ストリームの詳細監視は表示中に限定し、追加デーモンやポーリングは使わない。

主なファイル：`services/Volume.qml`、`modules/interface/bar/content/VolumeModule.qml`、このフォルダーの4つのQML。Hyprland側では `nucleus:audioMixer` のレイヤーにだけぼかしを指定する。

2026-10-28、Quickshell 0.3.2 / PipeWire 1.6.10 / Hyprland 0.56.2で確認。無音の実ストリーム3本で2アプリへの集約、他アプリへの非干渉、音量制限、ミュート／解除、仮想出力の追加・選択・復帰・削除、再生終了時の一覧更新を検証した。テスト後は元の出力・音量を維持して仮想デバイスを削除する。

```sh
python ~/arch-dotfiles/quickshell/nucleus-shell/tests/audio-mixer-smoke.py \
  --report /tmp/audio-mixer-smoke.json
```

実装前バックアップと確認記録：`~/.local/state/frosted-glass/20261028-214017-audio-mixer/`。

Quickshell公式仕様：

- [PipeWireオブジェクトの監視](https://quickshell.org/docs/v0.3.2/types/Quickshell.Services.Pipewire/PwObjectTracker/)
- [パネル外クリックの検出](https://quickshell.org/docs/v0.3.2/types/Quickshell.Hyprland/HyprlandFocusGrab/)
