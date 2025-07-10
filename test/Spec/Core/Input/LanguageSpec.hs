{-# LANGUAGE BlockArguments #-}
module Spec.Core.Input.LanguageSpec where

import ToneMap.Core.App.Domain ( Model(..) )
import ToneMap.Core.App.Language.Effect.Scripts
  ( empty
--  , assignInput
  )
import ToneMap.Core.Input.Language ( input, parseInputDeclarationL )
import ToneMap.Croquis.Interpreter ( interpret )
import Control.Monad.State ( execState )
import System.IO ( stdin )
import Test.Hspec

spec :: Spec
spec = do
  describe "parseInputDeclaration" do
    it "should parse input declaration" do
      let inputDecl = input stdin
          (model', _) = execState (parseInputDeclarationL inputDecl) (Model, empty)
      model'   `shouldBe` Model
--    effects' `shouldBe` (empty >> assignInput stdin)  -- Note: this wont work, there
                                                        --  is no equality for scripts.
      return ()

  describe "interpretParseInputDeclarationResult" do
    it "should interpret the parse input declaration result" do
      let inputDecl = input stdin
          (_, effects') = execState (parseInputDeclarationL inputDecl) (Model, empty)
      interpret effects'
--    effects' `shouldBe` (empty >> assignInput stdin)  -- Note: this wont work, there
                                                        --  is no equality for scripts.
      return ()
