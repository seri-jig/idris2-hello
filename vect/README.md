# 長さ付きベクタのデモ (Idris2)

Idris2 の依存型を使って、**長さを型に持つベクタ** `Vec n a` を自前で定義し、
「間違った使い方はそもそもコンパイルが通らない」ことを体験するデモです。

| 関数 | 型 | 保証されること |
| --- | --- | --- |
| `head` | `Vec (S n) a -> a` | 空のベクタには呼べない |
| `zip` | `Vec n a -> Vec n b -> Vec n (a, b)` | 長さが同じものしか組めない |
| `(++)` | `Vec n a -> Vec m a -> Vec (n + m) a` | 結果の長さは足し算 |
| `index` | `Fin n -> Vec n a -> a` | 範囲外アクセスが起きない |
| `transpose` | `Matrix r c a -> Matrix c r a` | 行と列が入れ替わる |
| `mult` | `Matrix n m a -> Matrix m p a -> Matrix n p a` | 内側の次元が合う行列しか掛けられない |

`%default total` を付けているので、すべての関数が全域 (クラッシュも無限ループもしない) であることもコンパイラが確認しています。
`head` に `[]` のケースを書いていないのに total と認められるのがポイントです。

## ビルドと実行

```sh
cd vect
idris2 --build vect.ipkg
./build/exec/vect
```

Idris2 0.7.0 での実行結果:

```
== 長さ付きベクタのデモ ==
v3                 = [1, 2, 3]
head v3            = 1
tail v3            = [2, 3]
v3 ++ v3 (長さ6)   = [1, 2, 3, 1, 2, 3]
zip v3 cs          = [(1, 'a'), (2, 'b'), (3, 'c')]
index 2 v3         = 3
replicate 4 'x'    = ['x', 'x', 'x', 'x']

m23 (2×3)          = [[1, 2, 3], [4, 5, 6]]
transpose m23 (3×2)= [[1, 4], [2, 5], [3, 6]]
m23 × m23ᵀ (2×2)   = [[14, 32], [32, 77]]
m23ᵀ × m23 (3×3)   = [[17, 22, 27], [22, 29, 36], [27, 36, 45]]
```

## コンパイルが通らない例

`src/Main.idr` の「5. コンパイルが通らない例」のコメントを外すと、実際に次のエラーになります。

### 空のベクタに `head`

```idris
bad1 : Int
bad1 = head []
```

```
If Main.Nil: When unifying:
    Vec 0 ?a
and:
    Vec (S ?n) ?a
Mismatch between: 0 and S ?n.
```

`[]` の長さは `0`、`head` が欲しいのは `S n` (1 以上)。`0 = S n` になる `n` はないので弾かれます。
実行時の「空リストの head」エラーが、型エラーに変わりました。

### 長さの違うベクタを `zip`

```idris
bad2 : Vec 3 (Int, Char)
bad2 = zip [1, 2, 3] ['a', 'b']
```

```
If Main.Nil: When unifying:
    Vec 0 Char
and:
    Vec 1 Char
Mismatch between: 0 and 1.
```

`['a', 'b']` を長さ 3 のベクタとして読もうとして、3 つ目の要素が足りない (`0` 個残りなのに `1` 個必要) と言われています。

### 次元の合わない行列の積

```idris
bad3 : Matrix 2 2 Int
bad3 = mult m23 m23
```

```
When unifying:
    Vec 2 (Vec 3 Int)
and:
    Matrix 3 3 Int
Mismatch between: 0 and 1.
```

(2×3) × (2×3) は内側の次元 (3 と 2) が合わないので掛けられません。
