# Frost Glass Shell

2026-10-28。現在の上部バー用に、白いすりガラスとLatte/Lavenderを使うシェルへ構成を変更。

2026-10-30更新：右側はFrostの操作端末、設定は中央に回転展開するFrost Studioへ移行。現在の構成・操作・検証は[FROST-STUDIO.md](FROST-STUDIO.md)を参照。以下の右ドロワーと中央通知の説明は移行前の記録。

## 操作

- 上部左：既存のメニュー・ワークスペース。専用ターミナルボタンは廃止。
- 中央時計の左クリック：カレンダー。展開後の時刻をもう一度押すと収納。月の前後移動と今月へ戻るボタン。
- 中央のジャケット／曲名の左クリック、中央の右クリック：音楽プレイヤー。
- 展開後のカレンダー／音符ボタン：同じガラス面の中で表示を切り替える。
- 音楽：再生・一時停止、前後の曲、シーク、複数プレイヤーの切り替え。既存MPRISサービスを使用。
- 上部右：既存のシステム情報・音量ミキサー・バッテリー・トレイ・ネットワークなど。
- 左右パネル：元のバー上の面から切り離され、下へ大きく展開。閉じるボタン、Esc、外側クリックで収納。右パネルは元の右バー位置を押しても収納する。同じ位置からポインターを離すまでホバーで開き直さない。
- 新着通知：中央の時計と同じ面が一時的に拡大。期限後に戻る。通知履歴とアクションは右パネルに保持。
- カレンダー／音楽／左右パネル／ミキサーは、操作先を切り替えたときに重複して開かない。

## 構成とモーション

- `Bar.qml` / `BarContent.qml`：上部を左右の浮遊カプセルへ分割。中央展開時に左右が各8px退く。ウィンドウ用の予約領域は展開中も一定。
- `FrostIsland.qml`：中央の時計・カレンダー・音楽・通知で背景を共有。コンパクト384×44、カレンダー620×388、音楽620×346、通知560×136（現在のFHD設定）。開く430ms、閉じる290ms。内容の切替時は高さ・幅を280msで変更。
- ジャケットは同じImageを28pxから194pxへ拡大しながら移動する。
- `FrostDrawer.qml`：左右のバー位置と幅から480/520px幅のパネルへ変形。内容は固定幅で、移動中の文字の折り返しを避ける。開く480ms、閉じる320ms。閉じた後は内容のLoaderを解放。
- `ShellMotion.qml`：中央の表示状態・画面・左右の変形率を共有し、パネル同士を調停。
- `NotifServer.received`：既存の通知履歴／期限処理を残して中央へ通知する。カレンダー・音楽・左パネルを操作中は既存のポップアップへフォールバック。右パネル表示中は履歴で確認。
- `appearance.animations.enabled=false`を尊重する。新しい常駐プロセスや待機中のポーリングタイマーは追加していない。

ネイティブのレイヤー全体は動かさず、内部のガラス図形と入力領域を変形する。透明部分はクリックを透過する。Hyprlandの`nucleus:bar`、`nucleus:frostIsland`、`nucleus:sidebarLeft/Right`には`no_anim`を指定し、ぼかしは透明画素を除外する。

現在の設計対象は上部バー。既存の下部・縦バー用コンテンツは残しているが、この再構成では実機検証していない。

## 診断・検証

```sh
qs -p ~/.config/quickshell/nucleus-shell ipc call glassShell status
qs -p ~/.config/quickshell/nucleus-shell ipc call glassShell open calendar eDP-1
qs -p ~/.config/quickshell/nucleus-shell ipc call glassShell hide
qs -p ~/.config/quickshell/nucleus-shell ipc call glassIsland-eDP-1 status
```

`tests/glass-shell-smoke.py`は実セッションで、変形サイズ・Esc・両パネル・途中での切り返し・実通知と期限・一時的なMPRISサービスに対する再生操作を確認する。テスト用プレイヤーは音声を出さず、終了時に撤去する。dbus-python、PyGObject、playerctlを使用。

変更前のバックアップとスクリーンショット、テスト結果：
`~/.local/state/frosted-glass/20261028-231756-glass-shell-rework/`

`before/`と`manifest.json`に変更前のファイルを保存。再生用の既存音量ミキサーについても、無音ストリームによる実機検証7項目を再実行済み。音量・既定の出力先を保持する。
