{-# LANGUAGE BlockArguments #-}
module Main where

import qualified CharGridSpec
import qualified CliOutputWorkerSpec
import qualified Spec.Core.Input.LanguageSpec
import qualified Spec.Croquis.InterpreterSpec
import Test.Hspec
import Test.Hspec.QuickCheck

main :: IO ()
main = hspec
  do modifyMaxSuccess (const 100)
       do CharGridSpec.spec
          CliOutputWorkerSpec.spec
          --Spec.Core.Input.LanguageSpec.spec
          Spec.Croquis.InterpreterSpec.spec
