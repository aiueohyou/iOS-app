# 計算機（iOS / SwiftUI）

シンプルなiPhone向け計算機アプリ。Macなしで、GitHub ActionsのmacOSランナーで未署名IPAをビルドし、ESignで署名してインストールする構成です。

- アプリ名: 計算機
- Bundle ID: `jp.hyou.calculator`
- 対応: iOS 17以上 / iPhone縦画面
- 機能: 四則演算、連続計算、%、+/-、小数点、AC、計算履歴（直近50件、消去可）、ダークデザイン、大きいボタン
- ダミーボタンなし（全ボタン実装済み）

## フォルダ構成

`ios-calculator-project.zip` を解凍すると、リポジトリのルートに置くファイル一式が入っています。

- `project.yml` — XcodeGen用プロジェクト定義
- `Calculator/Sources/*.swift` — SwiftUIアプリ本体
- `.github/workflows/build-ipa.yml` — GitHub Actionsビルド手順（未署名IPA生成）

## 手順

### 1. GitHubにpushする

1. GitHubで新しいリポジトリを作る（例: `ios-calculator`）。Actionsの無料枠を使いやすいのは公開リポジトリです。非公開でも動きますが、macOSランナーは無料枠の消費が大きい点に注意。
2. zipの中身をリポジトリのルートに置いて、`main` ブランチにpushする。

### 2. ActionsでIPAを作る

1. リポジトリの **Actions** タブを開く。
2. pushで自動的に「Build unsigned IPA」が走る（手動実行も可: Actions → Build unsigned IPA → Run workflow）。
3. 完了したら実行ページ下部の **Artifacts** から `Calculator-unsigned-ipa` をダウンロードし、中の `Calculator-unsigned.ipa` を取り出す。

### 3. ESignで署名して入れる

1. IPAをiPhoneに送る（AirDrop、ファイル共有など）。
2. ESignでIPAを読み込み、自分の証明書で署名してインストールする。
3. ホーム画面に「計算機」が追加されれば完了。

## 注意

- これは**未署名IPA**なので、そのままではインストールできません。ESign等での署名が必須です。
- 証明書が失効・取り消されるとアプリは起動しなくなります。その場合は再署名してください。
- 出所不明の証明書やESignにApple ID・パスワードを入力しないでください。
- まだ実ビルド・実機では未検証です。初回Actionsでエラーが出たら、そのログを送ってもらえれば直せます。
