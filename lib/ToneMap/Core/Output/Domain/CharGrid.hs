module ToneMap.Core.Output.Domain.CharGrid
  ( CharGrid, empty, diff ) where

import ToneMap.Core.Output.Domain.Pos ( Pos )
import ToneMap.Common.Function ((|>))

type CharGrid = [[Char]]

empty :: CharGrid
empty = [[]]

diff :: CharGrid -> CharGrid -> [(Pos,Char)]
diff old new =  zip (concat old) (concat new)
             |> addIndex
             |> filterChangedChars
             |> discardOldChar
             |> addPosition (rowSize new) 

addIndex :: [(Char,Char)] -> [(Int, (Char,Char))]
addIndex = zip [0..]

filterChangedChars :: [(Int, (Char,Char))] -> [(Int, (Char,Char))]
filterChangedChars = filter (\(_, (x,y)) -> x /= y) 

discardOldChar :: [(Int, (Char,Char))] -> [(Int,Char)]
discardOldChar = map (\(i, (_,y)) -> (i,y)) 

addPosition :: Int -> [(Int,Char)] -> [(Pos,Char)]
addPosition rowSize = map (\(i,c) -> ((mod rowSize i, div rowSize i), c))

rowSize :: CharGrid -> Int
rowSize charGrid = length (charGrid !! 0)
