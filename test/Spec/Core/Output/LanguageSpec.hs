{-# LANGUAGE BlockArguments #-}
module Spec.Core.Output.LanguageSpec where

import ToneMap.Core.App ( Model(..) )
import ToneMap.Core.Output.Language ( configOutput, parseOutputConfigurationL )
import ToneMap.Croquis.Interpreter ( interpretEffectL )
import Control.Monad.Free ( Free(..) )
import Control.Monad.State ( execState )
import System.IO ( stdin )
import Test.Hspec ( Spec, describe, it, shouldBe )

spec :: Spec
spec = do
  describe "parseOutputConfigurationL" do
    it "should parse output configuration without exceptions" do
      let (model, _) = execState (parseOutputConfigurationL outputConfig) initialState
      model `shouldBe` Model
--    actualEffects `shouldBe` expectedEffects
      return ()

  describe "interpretParseOutputConfigurationEffects" do
    it "should interpret the output configuration parse result" do
      let (_, effects) = execState (parseOutputConfigurationL outputConfig) initialState
      interpretEffectL effects
      
  where
    initialState = (Model, Pure ())
    outputConfig = configOutput stdin 100 100
