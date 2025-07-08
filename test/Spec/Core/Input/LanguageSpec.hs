{-# LANGUAGE BlockArguments #-}
module Spec.Core.Input.LanguageSpec where

import ToneMap.Core.App.Domain ( Model(..) )
import ToneMap.Core.App.Language.Effect.Scripts
  ( empty
--  , assignInput
  )
import ToneMap.Core.Input.Language ( input, parseInputDeclaration )
import ToneMap.Croquis.Interpreter ( interpret )
import System.IO ( stdin )
import Test.Hspec

spec :: Spec
spec = do
  describe "parseInputDeclaration" do
    it "should parse input declaration" do
      let inputDecl = input stdin
          (model', _) = parseInputDeclaration Model empty inputDecl
      model'   `shouldBe` Model
--    effects' `shouldBe` (empty >> assignInput stdin)  -- Note: this wont work, there
                                                        --  is no equality for scripts.
      return ()

  describe "interpretParseInputDeclarationResult" do
    it "should interpret the parse input declaration result" do
      let inputDecl = input stdin
          (_, effects') = parseInputDeclaration Model empty inputDecl
      interpret effects'
--    effects' `shouldBe` (empty >> assignInput stdin)  -- Note: this wont work, there
                                                        --  is no equality for scripts.
      return ()
