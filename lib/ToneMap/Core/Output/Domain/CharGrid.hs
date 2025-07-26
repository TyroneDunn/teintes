module ToneMap.Core.Output.Domain.CharGrid
  ( CharGrid
  , empty
  , diff
  , addPosition
  , getRowSize
  , PositionMap
  , charGridToPositionMap
  , indexedCharToPositionedChar
  ) where

import ToneMap.Core.Output.Domain.Pos ( Pos )
import ToneMap.Common.Function ( (|>) )

{- Note:
These functions and types will not behave as expected when grid
rules are broken - that is, every row in the character grid should
be equal in length.
The module makes special use of \NUL characters in comparing
character grids in the diff function. The module does not expect
the input of \NUL characters in the character grids, and therefore
they should not be used. Doing so will result in unexpected
and unanticipated behaviours.

When using the diff function the latter grid sets the standard for
the output grid size.
If the latter grid is smaller than the former, then the detail
from the former grid where the two do not overlap will be discarded.
In addition, If the latter grid is larger than the former,
then the former grid will be supplemented with \NUL characters so
that the two are the same size.
-}

type CharGrid = [[Char]]
type PositionMap = [(Pos,Char)]

empty :: CharGrid
empty = [[]]

diff :: CharGrid -> CharGrid -> [(Pos,Char)]
diff old new =  zipWithNullDefault (concat old) (concat new)
             |> appendIndex
             |> filterDifferingChars
             |> discardOldChar
             |> addPosition (getRowSize new) 

appendIndex :: [a] -> [(Int, a)]
appendIndex = zip [0..]

filterDifferingChars :: [(Int, (Char,Char))] -> [(Int, (Char,Char))]
filterDifferingChars = filter (\(_, (x,y)) -> x /= y) 

discardOldChar :: [(Int, (Char,Char))] -> [(Int,Char)]
discardOldChar = map (\(i, (_,y)) -> (i,y)) 

addPosition :: Int -> [(Int,Char)] -> [(Pos,Char)]
addPosition rowSize = map (indexedCharToPositionedChar rowSize)

indexedCharToPositionedChar :: Int -> (Int,Char) -> (Pos,Char)
indexedCharToPositionedChar rowSize (idx,c) =
  ((mod idx rowSize, quot idx rowSize), c)

getRowSize :: CharGrid -> Int
getRowSize charGrid = length (charGrid !! 0)


charGridToPositionMap :: CharGrid -> PositionMap
charGridToPositionMap charGrid =
     concat charGrid
  |> appendIndex
  |> addPosition (getRowSize charGrid)


zipWithDefault :: a -> [a] -> [b] -> [(a, b)]
zipWithDefault da = zip'
  where
    zip' []     []     = []
    zip' (_:_)  []     = []
    zip' []     (y:ys) = (da, y) : zip' [] ys
    zip' (x:xs) (y:ys) = (x, y)  : zip' xs ys 

zipWithNullDefault :: [Char] -> [Char] -> [(Char,Char)]
zipWithNullDefault = zipWithDefault '\NUL'
