{-# LANGUAGE BlockArguments #-}
module Main (main) where

import Test.Hspec
import Test.Hspec.QuickCheck
import Test.QuickCheck
import qualified CharGridSpec
import qualified CliOutputWorkerSpec

main :: IO ()
main = hspec
  do modifyMaxSuccess (const 1000)
       do CharGridSpec.spec
          CliOutputWorkerSpec.spec
