# Hello World

Idris2 の一番小さなプログラムです。

```idris
module Main

main : IO ()
main = putStrLn "Hello, World!"
```

- `main : IO ()` は「main は入出力をする、値を返さないアクション」という型宣言です。
- `putStrLn` で文字列を 1 行出力します。

## 実行方法

Idris2 0.7.0 で動作を確認しました。

### コンパイルして実行

```sh
cd hello
idris2 hello.idr -o hello
./build/exec/hello
```

出力：

```
Hello, World!
```

### REPL で実行

```sh
cd hello
idris2 hello.idr
```

REPL が起動したら `:exec main` と入力します（終了は `:q`）。

```
Main> :exec main
Hello, World!
```

## Idris2 のインストール

- macOS（Homebrew）: `brew install idris2`
- そのほか（Linux / WSL など）: パッケージマネージャ [pack](https://github.com/stefan-hoeck/idris2-pack) を使うか、[公式の手順](https://github.com/idris-lang/Idris2/blob/main/INSTALL.md) でソースからビルドします。
  ソースからビルドする場合は Chez Scheme と GMP が必要です（Ubuntu なら `sudo apt install chezscheme libgmp-dev`）。

```sh
git clone https://github.com/idris-lang/Idris2.git
cd Idris2
make bootstrap SCHEME=chezscheme
make install
export PATH="$HOME/.idris2/bin:$PATH"
```
