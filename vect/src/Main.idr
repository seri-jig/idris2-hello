||| 長さ付きベクタ (length-indexed vector) のデモ
|||
||| 型の中に「長さ」を持たせることで、
|||   * 空のベクタに head できない
|||   * 長さの違うベクタは zip できない
|||   * 行列の転置で行と列の数が型通りに入れ替わる
||| といった性質をコンパイル時に保証します。
module Main

import Data.Fin

%default total

-- 1. ベクタの定義 -------------------------------------------------------

||| 長さ n の、要素型 a のベクタ
data Vec : Nat -> Type -> Type where
  Nil  : Vec Z a
  (::) : a -> Vec n a -> Vec (S n) a

Show a => Show (Vec n a) where
  show xs = "[" ++ go xs ++ "]"
    where
      go : Vec m a -> String
      go []        = ""
      go [x]       = show x
      go (x :: ys) = show x ++ ", " ++ go ys

-- 2. 安全な head ---------------------------------------------------------

||| 長さが S n (つまり 1 以上) のベクタにしか呼べない。
||| [] のケースは型が合わないので書く必要すらない。それでも total。
head : Vec (S n) a -> a
head (x :: _) = x

tail : Vec (S n) a -> Vec n a
tail (_ :: xs) = xs

-- 3. 長さが型に現れる関数 ------------------------------------------------

||| 結合すると長さは足し算になる
(++) : Vec n a -> Vec m a -> Vec (n + m) a
[]        ++ ys = ys
(x :: xs) ++ ys = x :: (xs ++ ys)

||| map は長さを変えない
map : (a -> b) -> Vec n a -> Vec n b
map f []        = []
map f (x :: xs) = f x :: map f xs

||| 長さの等しいベクタ同士しか zip できない
zipWith : (a -> b -> c) -> Vec n a -> Vec n b -> Vec n c
zipWith f []        []        = []
zipWith f (x :: xs) (y :: ys) = f x y :: zipWith f xs ys

zip : Vec n a -> Vec n b -> Vec n (a, b)
zip = zipWith (,)

||| 同じ値を n 個並べる (n は型から推論される!)
replicate : (n : Nat) -> a -> Vec n a
replicate Z     _ = []
replicate (S k) x = x :: replicate k x

||| Fin n は「0 以上 n 未満の数」。範囲外アクセスは型レベルで起こらない。
index : Fin n -> Vec n a -> a
index FZ     (x :: _)  = x
index (FS i) (_ :: xs) = index i xs

-- 4. 行列の転置 ---------------------------------------------------------

||| rows 行 cols 列の行列
Matrix : Nat -> Nat -> Type -> Type
Matrix rows cols a = Vec rows (Vec cols a)

||| 転置すると型の rows と cols が入れ替わる
transpose : {cols : Nat} -> Matrix rows cols a -> Matrix cols rows a
transpose []          = replicate cols []
transpose (row :: rs) = zipWith (::) row (transpose rs)

||| 行列の積: (n×m) と (m×p) からしか作れず、結果は (n×p)
mult : Num a => {p : Nat} -> Matrix n m a -> Matrix m p a -> Matrix n p a
mult xs ys = map (\row => map (dot row) (transpose ys)) xs
  where
    sum : Vec k a -> a
    sum []        = 0
    sum (z :: zs) = z + sum zs
    dot : Vec k a -> Vec k a -> a
    dot u v = sum (zipWith (*) u v)

-- サンプルデータ ------------------------------------------------------

v3 : Vec 3 Int
v3 = [1, 2, 3]

cs : Vec 3 Char
cs = ['a', 'b', 'c']

m23 : Matrix 2 3 Int
m23 = [ [1, 2, 3]
      , [4, 5, 6] ]

-- 5. コンパイルが通らない例 ----------------------------------------------
--
-- 下のコメントを外すとコンパイルエラーになります (README 参照)。
--
-- bad1 : Int
-- bad1 = head []
--   -- [] の型は Vec 0 a だが、head は Vec (S n) a を要求する。
--   -- 0 = S n となる n は存在しないので型エラー。
--
-- bad2 : Vec 3 (Int, Char)
-- bad2 = zip [1, 2, 3] ['a', 'b']
--   -- 長さ 3 と長さ 2 は zip できない。
--
-- bad3 : Matrix 2 2 Int
-- bad3 = mult m23 m23
--   -- (2×3) × (2×3) は内側の次元が合わないので掛けられない。

-- 6. 実行 ---------------------------------------------------------------

main : IO ()
main = do
  putStrLn "== 長さ付きベクタのデモ =="
  putStrLn $ "v3                 = " ++ show v3
  putStrLn $ "head v3            = " ++ show (head v3)
  putStrLn $ "tail v3            = " ++ show (tail v3)
  putStrLn $ "v3 ++ v3 (長さ6)   = " ++ show (v3 ++ v3)
  putStrLn $ "zip v3 cs          = " ++ show (zip v3 cs)
  putStrLn $ "index 2 v3         = " ++ show (index 2 v3)
  putStrLn $ "replicate 4 'x'    = " ++ show (replicate 4 'x')
  putStrLn ""
  putStrLn $ "m23 (2×3)          = " ++ show m23
  putStrLn $ "transpose m23 (3×2)= " ++ show (transpose m23)
  putStrLn $ "m23 × m23ᵀ (2×2)   = " ++ show (mult m23 (transpose m23))
  putStrLn $ "m23ᵀ × m23 (3×3)   = " ++ show (mult (transpose m23) m23)
