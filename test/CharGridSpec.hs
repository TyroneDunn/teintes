{-# LANGUAGE BlockArguments #-}
module CharGridSpec (spec) where

import Test.Hspec
import Test.QuickCheck
import ToneMap.Core.Output.Domain.CharGrid


genCharGrid :: Gen CharGrid
genCharGrid = arbitrary `suchThat` rowsAreEqualInLength
                        `suchThat` includesNoNullCharacter

rowsAreEqualInLength :: CharGrid -> Bool
rowsAreEqualInLength xs = foldl (&&) True (map (== length (head xs)) (map length xs))

includesNoNullCharacter :: CharGrid -> Bool
includesNoNullCharacter css =
     (not ('\NUL' `elem` (concat css)))
  && (not ('\0'   `elem` (concat css)))


spec :: Spec
spec = do
  describe "empty" do
    it "should be an empty 2D list" do
      empty `shouldBe`    [[]]
      empty `shouldNotBe` []

  describe "indexedCharToPositionedChar" do
    it "maps to positioned char" $
      indexedCharToPositionedChar 5 (1,'a') `shouldBe` ((1,0),'a')

  describe "toPositionMap" do
    it "maps to position maps" do
      let cg0 = [['a','b','c']] :: CharGrid
          pm0 = [((0,0),'a'),((1,0),'b'),((2,0),'c')] :: PositionMap
      charGridToPositionMap cg0 `shouldBe` pm0 

      let cg1 = [ ['a','b'], ['c','d'] ] :: CharGrid
          pm1 = [ ((0,0),'a'), ((1,0),'b'), ((0,1),'c'), ((1,1),'d') ] :: PositionMap
      charGridToPositionMap cg1 `shouldBe` pm1

  describe "diff" do
    it "should return empty list when comparing two empty char grids" $
      diff empty empty `shouldBe` []

    it "should return empty list when comparing the same char grid" $
      property (\charGrid -> diff charGrid charGrid == [])
    
    it ("produces position map equal to the result of toPosition map when " ++
        "compared with an empty grid") $
      forAll genCharGrid $
        \charGrid -> let posMap = charGridToPositionMap charGrid
                     in  diff empty charGrid == posMap
