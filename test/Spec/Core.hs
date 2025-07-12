module Spec.Core where

import Test.Hspec

import qualified Spec.Core.Input.LanguageSpec
import qualified Spec.Core.Output.LanguageSpec
import qualified Spec.Core.Pigments.LanguageSpec

spec :: Spec
spec = do
  Spec.Core.Input.LanguageSpec.spec
  Spec.Core.Output.LanguageSpec.spec
  Spec.Core.Pigments.LanguageSpec.spec
