# SDDM Latte Glass

Hyprlockと同じ画像・Latte配色・左側の白いガラス風カードを使うQt 6テーマです。
ユーザー名は通常画面に表示せず、前回のユーザーとセッションを初期選択します。
必要な場合は左下からユーザーとセッションを切り替えられます。
Enterまたは入力欄の下のボタンでログインします。

背景は `../hypr/assets/lockscreen-fhd.jpg` からぼかし済みのFHD JPEGに変換した
`latte-glass/assets/background-fhd.jpg`（約103KB）です。ユーザーのホームを参照しないため、
ログイン前でもSDDMから読み込めます。

## プレビューと検証

SDDM 0.21.0 / Qt 6.12で確認しています。

```sh
sddm-greeter-qt6 --test-mode --theme "$PWD/sddm/latte-glass"
QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software \
  /usr/lib/qt6/bin/qmltestrunner -input sddm/tests
```

テストはEnterでの送信、記憶したアカウント・セッションの利用、認証失敗後の再試行、
パスワード消去、アカウント・セッション変更、認証中の重複送信防止を確認します。
実際の認証・電源操作はテストでは実行しません。

## 配置

必要なパッケージは `sddm`、`qt6-declarative`、`ttf-jetbrains-mono`、`noto-fonts-cjk` です。
公式Catppuccin Latte Lavenderカーソルの展開先を第1引数に渡します。
カーソルが既にシステムに入っている場合は省略できます。

```sh
sudo ./sddm/install.sh "$HOME/.local/share/icons/catppuccin-latte-lavender-cursors"
```

テーマを `/usr/share/sddm/themes/latte-glass/` にコピーし、
`/etc/sddm.conf.d/zz-latte-glass.conf` で有効化します。
既存設定と更新前のテーマは `/var/backups/sddm-latte-glass/日時/` に保存します。
既存の `theme.conf` は変更せず、SDDMや現在のセッションも再起動しません。
次のログアウト・起動時に新しいログイン画面が表示されます。

以前のテーマに戻す場合は追加した設定を無効化します。

```sh
sudo mv /etc/sddm.conf.d/zz-latte-glass.conf /etc/sddm.conf.d/zz-latte-glass.conf.disabled
```
