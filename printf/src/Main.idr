module Main

import Printf

%default total

greeting : String
greeting = printf "%s さんは %d 歳です" "せり" 20

report : String
report = printf "円周率はだいたい %f、成功率は 100%%" 3.14159

initial : String
initial = printf "頭文字は '%c'、Idris2 は楽しい？ %b" 'I' True

-- 部分適用もできる。型は String -> String
hello : String -> String
hello = printf "Hello, %s!"

main : IO ()
main = do
  putStrLn greeting
  putStrLn report
  putStrLn initial
  putStrLn (hello "World")
  putStrLn (hello "Idris2")
