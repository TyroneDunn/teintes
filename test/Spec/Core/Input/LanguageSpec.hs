{-# LANGUAGE BlockArguments #-}
module Spec.Core.Input.LanguageSpec where

import ToneMap.Core.App.Domain ( Model(..) )
import ToneMap.Core.App.Language.Effect.Scripts  -- ( assignInput )
import ToneMap.Core.Input.Language ( input, parseInputDeclarationL )
import ToneMap.Croquis.Interpreter ( interpretEffectL )
import Control.Monad.Free ( Free(..) )
import Control.Monad.State ( execState )
import System.IO ( stdin )
import Test.Hspec

{- TODO:
Define a method to test and ensure produced effects from parsing are as expected...  -}
spec :: Spec
spec = do
  describe "parseInputDeclarationL" do
    it "should parse input declaration without exceptions" do
      let inputDecl  = input stdin
          (model, _) = execState (parseInputDeclarationL inputDecl) (Model, Pure ())
      model `shouldBe` Model
--    effects' `shouldBe` (empty >> assignInput stdin)  -- Note: this wont work, there
                                                        --  is no equality for scripts.
      return ()

-- todo - define
-- parseInputApiL, parseInputEventL



{-
  describe "interpretParseInputDeclarationResult" do
    it "should interpret the input declaration parse result" do
      let inputDecl = input stdin
          (_, effects) = execState (parseInputDeclarationL inputDecl) (Model, Pure ())
      interpretEffectL effects
      return ()


data InputApiF next
  = StartListeningRequest (() -> next)
  | StopListeningRequest (() -> next)

data InputEventF next = KeyPressed Char (() -> next)
-}
