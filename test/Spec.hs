module Main (main) where

import Test.Hspec
import Test.QuickCheck
import qualified CharGridSpec

main :: IO ()
main = hspec $ do
  CharGridSpec.spec
