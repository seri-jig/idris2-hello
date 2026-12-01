||| 型安全な printf
|||
||| フォーマット文字列を「型レベルで」解析して、
||| printf が受け取る引数の型をコンパイル時に計算する。
module Printf

%default total

||| フォーマット文字列を解析した結果
public export
data Format : Type where
  ||| %d : 整数
  FInt    : Format -> Format
  ||| %s : 文字列
  FStr    : Format -> Format
  ||| %c : 文字
  FChar   : Format -> Format
  ||| %f : 浮動小数点数
  FDouble : Format -> Format
  ||| %b : 真偽値
  FBool   : Format -> Format
  ||| ふつうの文字
  FLit    : Char -> Format -> Format
  ||| おしまい
  FEnd    : Format

||| 文字のリストを Format に変換する
public export
parse : List Char -> Format
parse ('%' :: 'd' :: cs) = FInt    (parse cs)
parse ('%' :: 's' :: cs) = FStr    (parse cs)
parse ('%' :: 'c' :: cs) = FChar   (parse cs)
parse ('%' :: 'f' :: cs) = FDouble (parse cs)
parse ('%' :: 'b' :: cs) = FBool   (parse cs)
parse ('%' :: '%' :: cs) = FLit '%' (parse cs)
parse (c :: cs)          = FLit c  (parse cs)
parse []                 = FEnd

||| ★ここが主役：Format から「printf の型」を計算する関数
|||
||| 例: PrintfType (parse (unpack "%s は %d 歳"))
|||       = String -> Int -> String
public export
PrintfType : Format -> Type
PrintfType (FInt f)    = Int    -> PrintfType f
PrintfType (FStr f)    = String -> PrintfType f
PrintfType (FChar f)   = Char   -> PrintfType f
PrintfType (FDouble f) = Double -> PrintfType f
PrintfType (FBool f)   = Bool   -> PrintfType f
PrintfType (FLit _ f)  = PrintfType f
PrintfType FEnd        = String

||| 引数を1つずつ受け取りながら文字列を組み立てる
printfAcc : (fmt : Format) -> (acc : String) -> PrintfType fmt
printfAcc (FInt f)    acc = \i => printfAcc f (acc ++ show i)
printfAcc (FStr f)    acc = \s => printfAcc f (acc ++ s)
printfAcc (FChar f)   acc = \c => printfAcc f (acc ++ pack [c])
printfAcc (FDouble f) acc = \d => printfAcc f (acc ++ show d)
printfAcc (FBool f)   acc = \b => printfAcc f (acc ++ (if b then "true" else "false"))
printfAcc (FLit c f)  acc = printfAcc f (acc ++ pack [c])
printfAcc FEnd        acc = acc

||| 型安全な printf 本体
||| 戻り値の型が、引数の「値」である fmt によって決まる（依存型！）
export
printf : (fmt : String) -> PrintfType (parse (unpack fmt))
printf fmt = printfAcc (parse (unpack fmt)) ""

-- ---------------------------------------------------------------
-- 間違った使い方は「コンパイルエラー」になることを、コードで証明する。
-- `failing` ブロックの中身は型検査に失敗しなければならない。
-- もし通ってしまったら、逆にこのファイルのコンパイルが失敗する。
-- ---------------------------------------------------------------

failing
  -- %d に文字列を渡している
  bad1 : String
  bad1 = printf "%d 個" "たくさん"

failing
  -- 引数が足りない（結果はまだ関数なので String ではない）
  bad2 : String
  bad2 = printf "%s と %s" "りんご"

failing
  -- 引数が多すぎる
  bad3 : String
  bad3 = printf "こんにちは" "余計な引数"
