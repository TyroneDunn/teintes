{-# LANGUAGE BlockArguments #-}
module Spec.Core.Output.LanguageSpec where

import ToneMap.Core.App.Domain ( Model(..) )
import ToneMap.Core.Output.Language ( declareOutput, parseOutputDeclarationL )
import ToneMap.Croquis.Interpreter ( interpretEffectL )
import Control.Monad.Free ( Free(..) )
import Control.Monad.State ( execState )
import System.IO ( stdin )
import Test.Hspec ( Spec, describe, it, shouldBe )

spec :: Spec
spec = do
  describe "parseOutputDeclarationL" do
    it "should parse output declaration without exceptions" do
      let outputDecl = declareOutput stdin
          (model, _) = execState (parseOutputDeclarationL outputDecl) (Model, Pure ())
      model `shouldBe` Model
--    actualEffects `shouldBe` expectedEffects
      return ()

  describe "interpretParseOutputDeclarationEffects" do
    it "should interpret the output declaration parse result" do
      let outputDecl   = declareOutput stdin
          (_, effects) = execState (parseOutputDeclarationL outputDecl) (Model, Pure ())
      interpretEffectL effects
