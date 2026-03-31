# SambaConfig

Linux向けのSamba設定GUIツールです。  
廃止された **system-config-samba** の代替ソフトウェアです。  

<p align="center">
  <img src="HC/SambaConfig_for_PC_MainScreen_JP.png" width="600">
</p>

## 概要

SambaConfigは、`smb.conf`の編集、Sambaユーザ管理、`testparm`による設定検証、systemd経由での`smbd`/`nmbd`サービス制御、  
firewalldのポート管理を、1つのGUIアプリケーションで行うことができます。  

### 主な機能

- **smb.confの編集** - Samba設定ファイルをGUIで読み込み・編集・保存
- **設定の検証** - GUIから直接`testparm`を実行してsmb.confの構文をチェック
- **Sambaユーザ管理** - `smbpasswd` / `pdbedit`でSambaユーザの追加・削除
- **systemd連携** - `smbd` / `nmbd`サービスの起動・停止・状態確認
- **firewalld連携** - ポートの開放・閉鎖 (SMB, NetBIOS, LDAP, Kerberos, DNS等)
- **多言語対応** - 英語・日本語
- **ダーク/ライトテーマ** - Material Darkテーマがデフォルト、Lightテーマに切り替え可能
- **フォントサイズ調整** - 3段階 (小・標準・大)

### アーキテクチャ

```
SambaConfigApp (GUI, QML/C++)
  |
  |--[D-Bus]--> SambaConfigHelper (root権限で動作)
  |                 PolKitによる認証
  |                 smb.confの読み書き
  |                 testparm, smbpasswd, pdbeditの実行
  |                 リモートSambaサーバへの問い合わせ (libsmbclient)
  |
  |--[link]---> libSambaConfigUtility.so (共有ライブラリ)
  |                 ファイルパーミッション確認
  |                 プロセス実行ユーティリティ
  |                 ユーザ/グループ情報の取得
  |
  |--[D-Bus]--> org.freedesktop.systemd1 (systemd)
  |--[D-Bus]--> org.fedoraproject.FirewallD1 (firewalld)
```

**SambaConfigApp**は一般ユーザとして動作します。
root権限が必要な操作 (smb.confの読み書き、ユーザ管理等) は、D-Bus経由で**SambaConfigHelper**に委譲し、PolKit認証を行います。

### ディレクトリ構成

```
SambaConfigProject/
├── SambaConfigApp/             # メインGUIアプリケーション
│   ├── Source/                 # C++バックエンド
│   │   ├── ApplicationState    # アプリ設定・状態管理
│   │   ├── SambaConfigReader   # smb.confパーサー
│   │   ├── SambaConfigWriter   # smb.conf書き込み
│   │   ├── SambaService        # systemdサービス制御
│   │   ├── Testparm            # testparm実行
│   │   ├── SambaUserManager    # Sambaユーザー管理
│   │   ├── SambaUsersModel     # ユーザーリストモデル
│   │   ├── FirewalldManager    # firewalld管理
│   │   ├── SambaModel          # 共有セクションモデル
│   │   ├── PDBEdit             # pdbeditユーティリティ
│   │   ├── ValidUserManager    # ユーザーバリデーション
│   │   ├── FileDialogHelper    # ネイティブファイルダイアログ
│   │   ├── FileSelectDialog    # ファイル選択ヘルパー
│   │   └── main.cpp
│   ├── ScreenQML/              # 画面QMLファイル (14ファイル)
│   │   ├── Main.qml            # メインウィンドウ・ナビゲーション
│   │   ├── WelcomeSambaConfig  # ウェルカム画面
│   │   ├── SambaConfig         # Samba設定一覧
│   │   ├── SambaConfigMain     # 設定エディタメイン
│   │   ├── EditShareWindow     # 共有編集ダイアログ
│   │   ├── EditShareTab*       # 編集タブ (Basic/Advanced/Access/Global)
│   │   ├── SambaTest           # testparm実行
│   │   ├── SambaUserSettings   # ユーザー管理
│   │   ├── Firewalld           # Firewalld管理
│   │   ├── ModeSettings        # アプリ設定
│   │   └── AboutQt             # About Qt画面
│   ├── CustomQML/              # カスタムダイアログ (14ファイル)
│   │   ├── AddUserDialog       # ユーザー追加
│   │   ├── ChangePasswordDialog # パスワード変更
│   │   ├── DeleteUserDialog    # ユーザー削除
│   │   ├── FileSelectDialog    # ファイル選択
│   │   ├── FolderSelectDialog  # フォルダ選択
│   │   ├── ErrorDialog/Popup   # エラー表示
│   │   ├── CompletePopup       # 成功通知
│   │   ├── PasswordDialog      # パスワード入力
│   │   ├── SaveDialog          # 保存確認
│   │   ├── QuitDialog          # 終了確認
│   │   ├── RestartDialog       # 再起動確認
│   │   ├── WarningDialog       # 警告表示
│   │   └── SSHOptionListView   # SSHオプション
│   ├── JavaScript/             # JSユーティリティ
│   │   ├── ScreenHistory.js    # 画面遷移履歴管理
│   │   └── ScreenStates.js     # 画面状態定数
│   ├── Image/                  # アイコン画像
│   ├── i18n/                   # 翻訳ファイル (.ts)
│   ├── qtquickcontrols2.conf   # テーマ設定
│   └── CMakeLists.txt
├── SambaConfigHelper/          # D-Busヘルパー (root権限)
│   ├── SambaConfigHelper       # メインヘルパー実装
│   ├── SambaConfigAdaptor      # D-Busアダプタ (自動生成)
│   ├── AuthCallback            # libsmbclient認証コールバック
│   ├── PDB                     # Passdbアクセス
│   ├── dbus/                   # D-Bus XMLインターフェース定義
│   ├── cmake/                  # CMakeモジュール
│   ├── SMB/                    # Sambaライブラリヘッダー
│   ├── i18n/                   # 翻訳ファイル
│   └── CMakeLists.txt
├── SambaConfigUtility/         # 共有ライブラリ (libSambaConfigUtility.so)
│   ├── SambaConfigUtility      # ユーティリティ実装
│   ├── i18n/                   # 翻訳ファイル
│   └── CMakeLists.txt
├── D-Bus/                      # D-Bus設定テンプレート (.conf.in, .service.in)
├── Polkit/                     # Polkitポリシー (.policy.in)
├── SELinux/                    # SELinuxポリシー (.te, .fc, .if)
├── DeskopEntry/                # デスクトップエントリ (.desktop.in)
├── Scripts/                    # ラッパースクリプト (.sh.in)
├── HC/                         # スクリーンショット画像
├── ThirdPartyLicenses/         # サードパーティライセンス
├── packaging/                  # パッケージング (debian/, rpm/)
└── CMakeLists.txt              # トップレベルビルド設定
```


## 動作要件

### 対応プラットフォーム

- SUSE Linux Enterprise / openSUSE Leap (主要対象)
- Debian 13 Trixie
- 必要な依存関係を満たすその他のLinuxディストリビューション

### 依存関係

| 依存パッケージ | コンポーネント | 備考 |
|---|---|---|
| **Qt 6.2以上** | Core, DBus, Gui, Widgets, Quick, QuickControls2, Concurrent, Xml, LinguistTools | [qt.io](https://www.qt.io/) (LGPL) |
| **PolkitQt6-1** | Core, Agent | [PolkitQt-1](https://api.kde.org/polkit-qt-1/html/) (LGPL) |
| **Polkit** | - | [Polkit](https://www.freedesktop.org/software/polkit/docs/latest/) (LGPL) |
| **libsmbclient** | - | Sambaクライアントライブラリ |
| **pkg-config** | - | ビルド時のライブラリ検出 |
| **CMake 3.21以上** | - | ビルドシステム |
| **C++17対応コンパイラ** | - | GCC 10以上 / Clang 12以上 |

#### オプション依存関係

| 依存パッケージ | 用途 |
|---|---|
| **selinux-policy-devel, policycoreutils** (SUSE) / **libselinux1-dev, libsepol-dev, selinux-policy-dev** (Debian) | SELinuxポリシーモジュールのビルド (`-DENABLE_SELINUX=ON`) |

### パッケージインストール例

**SUSE Linux Enterprise/ openSUSE Leap**  

```bash
sudo zypper install \
    qt6-core-devel qt6-dbus-devel qt6-gui-devel qt6-widgets-devel \
    qt6-quick-devel qt6-quickcontrols2-devel qt6-concurrent-devel \
    qt6-xml-devel qt6-linguist-devel \
    polkit-devel libpolkit-qt6-1-devel samba-devel \
    cmake gcc-c++ pkg-config
```

**Debian 13 Trixie**  

```bash
sudo apt install \
    qt6-base-dev qt6-declarative-dev qt6-tools-dev qt6-tools-dev-tools \
    libpolkit-qt6-1-dev libpolkit-gobject-1-dev \
    libsmbclient-dev samba-client \
    cmake g++ pkg-config
```

> **注意:**  
> ソースからビルドする必要があります: <https://invent.kde.org/libraries/polkitqt-1>
>
> ディストリビューションのQt 6やlibsmbclientのバージョンが古い場合も、  
> ソースからビルドし、`-DWITH_POLQT_DIR` / `-DWITH_SMB_DIR` オプションでパスを指定できます。  

## ビルド

### Debugビルド

```bash
cmake -B Debug -S . -DCMAKE_BUILD_TYPE=Debug
cmake --build Debug
```

### Releaseビルド

```bash
cmake -B Release -S . -DCMAKE_BUILD_TYPE=Release
cmake --build Release
```

### ビルドオプション

| オプション | デフォルト | 説明 |
|---|---|---|
| `ENABLE_SELINUX` | `OFF` | SELinuxポリシーモジュールをビルド・インストールする |
| `ENABLE_WRAPPER_SCRIPT` | `OFF` | SambaConfig.shラッパースクリプトをインストールする |
| `WITH_POLQT_DIR` | (自動検出) | PolkitQt6のインストールディレクトリ |
| `WITH_SMB_DIR` | (自動検出) | smbclientライブラリのディレクトリ |

全オプション指定例:

```bash
cmake -B Release -S . \
    -DCMAKE_BUILD_TYPE=Release \
    -DENABLE_SELINUX=ON \
    -DENABLE_WRAPPER_SCRIPT=ON \
    -DWITH_POLQT_DIR=/usr/lib64/cmake/PolkitQt6-1
```


## インストール

```bash
sudo cmake --install Release --prefix /usr/local
```

インストールされるファイル:

| コンポーネント | パス |
|---|---|
| GUIアプリケーション | `/usr/local/bin/SambaConfig` |
| ラッパースクリプト | `/usr/local/bin/SambaConfig.sh` |
| D-Busヘルパー | `/usr/local/bin/SambaConfigHelper` |
| 共有ライブラリ | `/usr/local/lib64/libSambaConfigUtility.so` |
| D-Bus設定 | `/etc/dbus-1/system.d/org.presire.sambaconfig.conf` |
| D-Busサービス | `/etc/dbus-1/system-services/org.presire.sambaconfig.service` |
| PolKitポリシー | `/etc/polkit-1/actions/org.presire.sambaconfig.policy` |
| デスクトップエントリ | `/usr/share/applications/SambaConfig.desktop` |
| アイコン | `/usr/share/icons/hicolor/128x128/apps/SambaConfig.png` |

### SELinuxポリシー (オプション)

`-DENABLE_SELINUX=ON`でビルドした場合:  

```bash
# ポリシーモジュールのロード
sudo semodule -i /usr/local/share/selinux/packages/sambaconfig.pp

# ファイルコンテキストの適用
sudo restorecon -Rv /usr/local/bin/SambaConfig*
sudo restorecon -Rv /usr/local/bin/SambaConfigHelper
sudo restorecon -Rv /usr/local/lib64/libSambaConfigUtility*
```


## 使い方

### 起動

デスクトップメニューから起動するか、コマンドラインで実行します。  

```bash
SambaConfig.sh
```

> **注意:**  
> rootユーザとして起動すると警告ダイアログが表示されます。  
> 一般ユーザとして実行することを推奨します。  
> root権限が必要な操作はD-Bus/PolKit経由で行われます。  

### キーボードショートカット

| キー | 操作 |
|---|---|
| `Ctrl+Q` | アプリケーションの終了 |
| `Shift+Esc` / `Home` | ホーム画面に戻る |
| マウスの戻る/進むボタン | 画面間のナビゲーション |
| `Ctrl+PgUp` / `Ctrl+PgDn` | 共有編集ダイアログのタブ切り替え |
| `Alt+L` | Firewalldゾーン読み込み |
| `Alt+R` | smb.conf読み込み / 設定リセット |
| `Alt+W` | smb.conf書き込み |
| `Alt+C` | testparm実行 / キャンセル |
| `Alt+A` | 共有設定の追加(保存) |
| `Alt+S` | 設定保存 |

### Samba設定の編集

メイン画面の**[Samba]**ボタンをクリックします。  

1. `smb.conf`のパスを選択し、**[Load]**をクリックする。  
2. セクション (`[global]`, `[homes]`, ユーザ定義の共有) がリストに表示される。  
3. セクションをダブルクリックすると、設定エディタが開く。  

<div align="center">
<table>
  <tr>
    <th align="center">読み込み前</th>
    <th align="center">ファイル選択</th>
  </tr>
  <tr>
    <td align="center"><img src="HC/SambaConfig_for_PC_Config_Main_Before_Load_JP.png" width="400"></td>
    <td align="center"><img src="HC/SambaConfig_for_PC_Config_Main_Select_File_JP.png" width="400"></td>
  </tr>
  <tr>
    <th align="center" colspan="2">読み込み後</th>
  </tr>
  <tr>
    <td align="center" colspan="2"><img src="HC/SambaConfig_for_PC_Config_Main_After_Load_JP.png" width="400"></td>
  </tr>
</table>
</div>

#### セクション設定

**[global]セクション:**  
- 共有名の変更
- ユーザ・グループのアクセス権限設定

**ユーザ定義セクション:**  
- ディレクトリパス
- 共有名
- 読み取り/書き込み権限
- 表示/非表示
- 説明
- ユーザ・グループのアクセス権限設定

<div align="center">
<table>
  <tr>
    <th align="center">[global] 基本設定</th>
    <th align="center">[users] 基本設定</th>
  </tr>
  <tr>
    <td align="center"><img src="HC/SambaConfig_for_PC_Edit_global_JP.png" width="400"></td>
    <td align="center"><img src="HC/SambaConfig_for_PC_Edit_users_Basic_JP.png" width="400"></td>
  </tr>
  <tr>
    <th align="center" colspan="2">[users] 詳細設定</th>
  </tr>
  <tr>
    <td align="center" colspan="2"><img src="HC/SambaConfig_for_PC_Edit_users_Advanced_JP.png" width="400"></td>
  </tr>
</table>
</div>

**詳細設定** (ユーザ定義セクション):
- ファイル/ディレクトリパーミッション: `create mask`, `directory mask`, `force create mode`, `force directory mode`
- 継承: `inherit acls`, `inherit permissions`, `inherit owner`
- アクセス制限: `hosts allow`, `hosts deny`, `write list`, `read list`, `admin users`, `invalid users`
- ゲストアクセス: `guest ok`, `guest only`
- ファイル制御: `veto files`, `hide dot files`, `store dos attributes`, `follow symlinks`, `wide links`
- その他: `force user`, `force group`, `vfs objects`, `oplocks`, `access based share enum`

#### アクセス制御設定

セクションごとにアクセス制御を設定できます。  

- **全ユーザ・グループを許可**
- **ユーザ・グループを手動で指定** - `pdbedit`の出力から選択。グループ名には`@`が付与される

<div align="center">
<table>
  <tr>
    <th align="center">全ユーザ許可</th>
    <th align="center">手動選択</th>
  </tr>
  <tr>
    <td align="center"><img src="HC/SambaConfig_for_PC_Edit_Access_1_JP.png" width="400"></td>
    <td align="center"><img src="HC/SambaConfig_for_PC_Edit_Access_2_JP.png" width="400"></td>
  </tr>
  <tr>
    <th align="center" colspan="2">アクセス制御の詳細</th>
  </tr>
  <tr>
    <td align="center" colspan="2"><img src="HC/SambaConfig_for_PC_Edit_Access_3_JP.png" width="400"></td>
  </tr>
</table>
</div>

### smb.confの検証

メイン画面の**[Samba Test]**ボタンをクリックします。  

`testparm`コマンドを実行して、smb.confの構文を検証します。  
`testparm`コマンドのオプションやパスを指定することもできます。  

<p align="center">
  <img src="HC/SambaConfig_for_PC_SambaTest_JP.png" width="600">
</p>

### Sambaユーザ管理

メイン画面の**[Samba User]**ボタンをクリックします。  

- **ユーザ追加** - `smbpasswd -a`で新しいSambaユーザを作成
- **パスワード変更** - 既存Sambaユーザのパスワードを変更
- **ユーザ削除** - `smbpasswd -x`でSambaユーザを削除

ユーザ管理操作にはPolKit認証が必要です。

<p align="center">
  <img src="HC/SambaConfig_for_PC_Add_SambaUser_JP.png" width="600">
</p>

### Firewalld設定

メイン画面の**[Firewalld]**ボタンをクリックします。  

1. **[Load Zones]**ボタンを押して利用可能なゾーンを読み込む。  
2. ドロップダウンからゾーンを選択する。  
3. **[+]**ボタンを押してポート番号とプロトコル (TCP / UDP) を指定する。  
4. **[Open Port]**または**[Close Port]**をクリックする。  

<div align="center">
<table>
  <tr>
    <th align="center">Firewalldメイン</th>
    <th align="center">ゾーン選択</th>
  </tr>
  <tr>
    <td align="center"><img src="HC/SambaConfig_for_PC_Firewalld_Main_JP.png" width="400"></td>
    <td align="center"><img src="HC/SambaConfig_for_PC_Firewalld_Zone_JP.png" width="400"></td>
  </tr>
  <tr>
    <th align="center" colspan="2">ポート設定</th>
  </tr>
  <tr>
    <td align="center" colspan="2"><img src="HC/SambaConfig_for_PC_Firewalld_Port_JP.png" width="400"></td>
  </tr>
</table>
</div>

### systemdサービス制御

メイン画面からSambaサービス (`smbd` / `nmbd`) の起動・停止・状態確認を行えます。

<p align="center">
  <img src="HC/SambaConfig_for_PC_Systemd_JP.png" width="600">
</p>

### アプリケーション設定

メイン画面の**[Mode]**ボタンをクリックします。  

<p align="center">
  <img src="HC/SambaConfig_for_PC_Mode_JP.png" width="600">
</p>

| 設定項目 | 説明 |
|---|---|
| **Server Mode** | ON: ローカルにインストールされたSambaを設定。OFF: リモートサーバのSambaを設定。 |
| **Need Administrator Password** | 有効にすると、特権操作時にPolKit認証 (管理者パスワード) が必要になる。 |
| **Font Size** | フォントサイズの調整 (小 / 標準 / 大)。 |
| **Dark Theme** | ダークテーマとライトテーマの切り替え。反映にはアプリケーションの再起動が必要。 |
| **Language** | 言語の切り替え (英語 / 日本語)。反映にはアプリケーションの再起動が必要。 |


### About Qt

メイン画面の**[About Qt]**ボタンをクリックすると、Qtのバージョン情報とライセンス情報を表示します。


## セキュリティ

- root権限操作は全て**SambaConfigHelper**がD-Bus経由で処理
- 全D-Busメソッドに**PolKit**認証を適用 (デフォルトは`auth_admin`)
- ファイルパスのバリデーションによるパストラバーサル攻撃の防止
- D-Busバスポリシーによりサービス所有をrootに制限
- SELinuxポリシーモジュールによる強制アクセス制御に対応

## ライセンス

本ソフトウェアは**GNU General Public License v3.0 (GPLv3)**の下で公開されています。  

Copyright (C) 2026 Presire  

サードパーティのライセンスファイルは`ThirdPartyLicenses/`ディレクトリに格納されています。  

| ライブラリ | ライセンス | ファイル |
|---|---|---|
| Qt | LGPL-3.0 | `ThirdPartyLicenses/Qt/LGPL-3.0.txt` |
| Polkit-Qt1 | LGPL-2.0-or-later | `ThirdPartyLicenses/Polkit-Qt1/LGPL-2.0-or-later.txt` |
| Polkit | LGPL-2.0-or-later | `ThirdPartyLicenses/Polkit/LGPL-2.0-or-later.txt` |
| Samba | GPL-3.0 | `ThirdPartyLicenses/Samba/GPL-3.0.txt` |
