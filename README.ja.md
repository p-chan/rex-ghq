# rex-ghq

[English](README.md) | 日本語

Superlogical のターミナル [Rex](https://www.superlogical.com/rex) のプラグインです。[ghq](https://github.com/x-motemen/ghq) で管理しているリポジトリを Rex のパレットから選ぶと、そこを作業ディレクトリにした新しいタブが開きます。

コマンドパレット（または割り当てたキー）から **Open ghq Repository** を開き、文字を入力してリポジトリを絞り込み、Enter で確定します。タブは今のセッションに開きます。Esc で取り消せます。

## 必要なもの

- [カスタム UI](https://www.superlogical.com/rex/docs/customize/custom-ui) に対応した Rex
- Rex のサーバーが動くマシンにインストールされた ghq

Rex のサーバーには、シェルの起動ファイルで設定した `PATH` が引き継がれないことがあり、そのままでは ghq を見つけられない場合があります。そのとき rex-ghq は、ログインシェルに ghq の場所を尋ねます（`$SHELL -lc 'command -v ghq'`）。それでも見つからない場合は、`ghq` オプションでフルパスを指定してください。

## インストール

プラグインは `setup` 関数を持つ Lua モジュール `lua/rex-ghq/init.lua` です。

### Amber

[Amber](https://github.com/rawnly/amber) を使う場合は、plugins に追加して `amber install` を実行します。

```lua
amber.setup({
  plugins = {
    { "p-chan/rex-ghq", opts = { key = "cmd+g" } },
  },
})
```

### rexd

[rexd](https://github.com/tornikegomareli/rexd) を使う場合は、次のコマンドを実行します。

```sh
rexd install p-chan/rex-ghq
```

### 手動

`ghq get p-chan/rex-ghq` などでリポジトリを取得し、`~/.config/rex/init.lua` に次の内容を追加します。パスは取得した場所に合わせて書き換えてください。

```lua
local dir = os.getenv("HOME") .. "/ghq/github.com/p-chan/rex-ghq"
package.path = dir .. "/lua/?/init.lua;" .. package.path

require("rex-ghq").setup({
  key = "cmd+g",
})
```

最後に `rex config reload` を実行します。

## オプション

| オプション | 既定値 | 説明 |
|---|---|---|
| `key` | なし | アクションに割り当てるキー（例: `"cmd+g"`） |
| `name` | `"ghq_open"` | アクションの名前 |
| `title` | `"Open ghq Repository"` | パレットとピッカーに表示するタイトル |
| `ghq` | `"ghq"` | ghq のコマンド名、またはフルパス |
| `flavor` | `"com.superlogical.terminal.shell"` | 新しいタブのブロックの flavor |

アクションに自分でキーを割り当てることもできます。

```lua
rex.bind("cmd+g", "ghq_open")
```

## 開発

フォーマッタ（[StyLua](https://github.com/JohnnyMorganz/StyLua)）とリンター（[selene](https://github.com/Kampfkarren/selene)）は [mise](https://mise.jdx.dev) で管理していて、バージョンは `mise.toml` で固定しています。CI でも同じチェックを実行します。

```sh
mise install           # StyLua と selene をインストールする
mise run format        # Lua のファイルを整形する
mise run format:check  # Lua のファイルが整形済みか確かめる
mise run lint          # Lua のファイルをリントする
```

selene は、`rex` グローバルを `rex.yml` で知ります。`rex.yml` には、このプラグインが呼ぶ関数とその引数を書いています。ほかの関数を呼ぶときは、[Rex の Lua API リファレンス](https://www.superlogical.com/rex/docs/reference/lua)を見て、先に `rex.yml` に追加してください。

## ライセンス

[MIT](LICENSE)
