{-# LANGUAGE BlockArguments #-}
module Main where

import qualified CharGridSpec
import qualified Spec.Core.Input.LanguageSpec
import qualified Spec.Core.Output.LanguageSpec
import qualified Spec.Core.Pigments.LanguageSpec
import qualified Spec.Croquis.InterpreterSpec
import qualified Spec.Croquis.Input.InterpreterSpec
import qualified Spec.Croquis.Output.InterpreterSpec
import Test.Hspec
import Test.Hspec.QuickCheck

main :: IO ()
main = hspec
  do modifyMaxSuccess (const 100)
       do CharGridSpec.spec
          Spec.Core.Input.LanguageSpec.spec
          Spec.Core.Output.LanguageSpec.spec
          Spec.Core.Pigments.LanguageSpec.spec
          Spec.Croquis.InterpreterSpec.spec
          Spec.Croquis.Input.InterpreterSpec.spec
          Spec.Croquis.Output.InterpreterSpec.spec
