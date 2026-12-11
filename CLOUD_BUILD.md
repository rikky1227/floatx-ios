# FLOAT X をスマホだけでIPAにする手順（クラウドビルド）

パソコンなしで、スマホのブラウザ操作だけで「未署名IPA」を作る手順。
使うのは GitHub（無料）のクラウドMac（GitHub Actions）。

全体の流れ：

1. このプロジェクトを GitHub に置く
2. GitHub Actions でビルド → 未署名IPA（FloatX-unsigned.ipa）ができる
3. IPAをスマホにダウンロード
4. 自分で用意した証明書＋署名アプリ（ESignなど）で署名してインストール

---

## 手順1：GitHubにプロジェクトを置く

1. iPhoneのSafariで github.com を開き、アカウントを作成（無料）。
2. 右上の「＋」→「New repository」で新しいリポジトリを作る（名前は例：`floatx-ios`、Public / Private どちらでも可）。
3. このZIPを解凍し、中身をリポジトリにアップロードする。
   - GitHubのリポジトリ画面 →「Add file」→「Upload files」からファイルを選ぶ。
   - **注意**：`.github/workflows/build-ipa.yml` も必ず含めること（隠しフォルダなので解凍時に見落としやすい）。このファイルが無いと手順2が動かない。
   - フォルダ構成が崩れないように、`FloatX.xcodeproj`、`FloatX` フォルダ、`.github` フォルダをそのままの形で上げる。

## 手順2：クラウドでビルドして未署名IPAを作る

1. リポジトリの「Actions」タブを開く（初回は「I understand my workflows, go ahead and enable them」を押して有効化）。
2. 左の一覧から「Build unsigned IPA」を選び、「Run workflow」→「Run workflow」を押す。
3. 数分待つと実行が完了する（緑のチェック）。開くと一番下の「Artifacts」に `FloatX-unsigned-ipa` が出る。
4. それをダウンロードすると `FloatX-unsigned.ipa` が手に入る（ZIPで届いたら、中の .ipa を取り出す）。

- 料金：GitHub Actions の macOS ビルドは無料枠があります（パブリックリポジトリは無料枠が広め、プライベートは月ごとの無料分数あり）。このアプリのビルドは1回数分程度です。
- **ビルドが失敗したら**：失敗した実行のログ（赤い×のステップの内容）を Muse に送ってください。プロジェクト側を直して新しいZIPを渡します。

## 手順3：署名してインストール

1. 自分で用意した証明書（.p12＋パスワード、.mobileprovision）を署名アプリ（ESign等）にインポート。
2. `FloatX-unsigned.ipa` を署名アプリに取り込み、証明書を選んで署名→インストール。
3. 「設定 → 一般 → VPNとデバイス管理」で証明書を信頼（必要な場合）。

- 注意：出所不明の無料証明書は失効が早く、途中でアプリが開けなくなることがあります。自分で取得した証明書が確実です。
- 署名の有効期限が切れたら、同じIPAに署名し直せば再インストールできます（データは消える場合があります）。

## この方法でも変わらない制限

- サイドバーはFLOAT Xアプリの中だけ（他のアプリの上には出せない、iOSの仕様）。
- アプリ起動はURLスキーム対応アプリのみ（LINE / X / Instagram / YouTube / Googleマップ等のプリセット＋App Store検索・手動で追加したリンク）。App Storeから追加したアプリは、対応していない場合にストアページやWebが開くことがあります。
- インストール済みアプリの一覧取得はiOSではできない。
