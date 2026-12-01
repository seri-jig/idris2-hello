# 型安全な printf（Idris2）

フォーマット文字列の **中身** から、`printf` が受け取る引数の **型** をコンパイル時に計算するデモです。
依存型（値に依存する型）があるからこそ書ける、Idris2 らしい例です。

```idris
printf : (fmt : String) -> PrintfType (parse (unpack fmt))
```

戻り値の型 `PrintfType ...` が、引数の値 `fmt` によって決まります。

## 使える指定子

| 指定子 | 引数の型 |
|---|---|
| `%d` | `Int` |
| `%s` | `String` |
| `%c` | `Char` |
| `%f` | `Double` |
| `%b` | `Bool` |
| `%%` | （`%` そのもの） |

## REPL で型を見てみる

```
$ idris2 src/Printf.idr
Printf> :t printf "%s さんは %d 歳です"
printf (fromString "%s さんは %d 歳です") : String -> Int -> String
Printf> :t printf "Hello, %s!"
printf (fromString "Hello, %s!") : String -> String
Printf> :t printf "%f%c%b"
printf "%f%c%b" : Double -> Char -> Bool -> String
```

（REPL では日本語部分が `\12373` のようにエスケープ表示されます）

## 間違った使い方はコンパイルエラー

```idris
bad : String
bad = printf "%d 個" "たくさん"
```

```
Error: While processing right hand side of bad. Can't find an implementation for FromString Int.
```

`%d` には `Int` が必要なのに文字列を渡したので、実行する前に弾かれます。
`src/Printf.idr` の末尾には、このような「失敗するはずのコード」を `failing` ブロックで書いてあり、
**間違いが本当にエラーになること自体がコンパイル時に検査されます**（通ってしまったらビルドが失敗します）。

## ビルドと実行

Idris2 0.7.0 で確認しました。

```sh
cd printf
idris2 --build printf.ipkg
./build/exec/printf-demo
```

実行結果:

```
せり さんは 20 歳です
円周率はだいたい 3.14159、成功率は 100%
頭文字は 'I'、Idris2 は楽しい？ true
Hello, World!
Hello, Idris2!
```

## しくみ

1. `parse` がフォーマット文字列（`List Char`）を `Format` というデータ型に変換
2. `PrintfType` が `Format` から型を計算（`%d` なら `Int -> ...`、文字なら素通り、最後は `String`）
3. `printfAcc` が引数を1つずつ受け取りながら文字列を組み立てる

`parse` と `PrintfType` は普通の関数ですが、型検査のときに文字列リテラルに対して評価されるので、
型の中で使えます。
