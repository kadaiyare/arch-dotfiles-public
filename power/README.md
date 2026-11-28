# 普段使いの電源設定

TLP 1.10.2を使用し、AC接続時もバランスプロファイルで動作させます。
設定は `tlp/90-desktop-balanced.conf` を `/etc/tlp.d/90-desktop-balanced.conf` に配置しています。
`/etc/tlp.conf` に同じ項目を明示した場合は、そちらが優先されます。

```sh
sudo install -m 644 power/tlp/90-desktop-balanced.conf /etc/tlp.d/90-desktop-balanced.conf
sudo tlp start
```

この環境では `platform_profile=balanced`、CPUのEPPは `balance_power` になります。
TLP 1.10.2の設定値には `BAL` を指定します。

ゲームなどで一時的に性能優先へ切り替える場合と、普段の自動設定へ戻す場合:

```sh
sudo tlp performance
sudo tlp start
```

2026-10-18、未使用でコンテナが動いていなかったDockerは自動起動を無効化し、
Dockerとcontainerdを停止しました。イメージ・ボリューム・コンテナのデータは削除していません。
必要になった場合は `sudo systemctl enable --now docker.service` で再開できます。
