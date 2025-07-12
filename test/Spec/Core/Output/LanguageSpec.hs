{-# LANGUAGE BlockArguments #-}
module Spec.Core.Output.LanguageSpec where

import ToneMap.Core.App.Domain ( Model(..) )
import ToneMap.Core.App.Language.Effect.Scripts  -- ( assignOutput )
import ToneMap.Core.Output.Language ( declareOutput, parseOutputDeclarationL )
import ToneMap.Croquis.Interpreter ( interpretEffectL )
import Control.Monad.Free ( Free(..) )
import Control.Monad.State ( execState )
import System.IO ( stdin )
import Test.Hspec

spec :: Spec
spec = do
  describe "parseOutputDeclarationL" do
    it "should parse output declaration without exceptions" do
      let outputDecl   = declareOutput stdin
          (model, _) = execState (parseOutputDeclarationL outputDecl) (Model, Pure ())
      model `shouldBe` Model
--    effects' `shouldBe` (empty >> assignOutput stdin)  -- Note: this wont work, there
                                                        --  is no equality for scripts.
      return ()
{-
  describe "interpretParseOutputDeclarationResult" do
    it "should interpret the output declaration parse result" do
      let outputDecl = output stdin
          (_, effects) = execState (parseOutputDeclarationL outputDecl) (Model, Pure ())
      interpretEffectL effects
      return ()
-}
