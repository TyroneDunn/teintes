{-# LANGUAGE BlockArguments #-}
module Spec.Core.Input.LanguageSpec where

import ToneMap.Core.App ( Model(..) )
import ToneMap.Core.Input.Language
  ( input
  , keyPressed
  , parseInputDeclarationL
  , parseInputApiL
  , parseInputEventL
  , requestStartListening
  , requestStopListening
  )
import ToneMap.Croquis.Interpreter ( interpretEffectL )
import Control.Monad.Free ( Free(..) )
import Control.Monad.State ( execState )
import System.IO ( stdin )
import Test.Hspec ( Spec, describe, it, shouldBe )

{- TODO:
Define a method to test and ensure produced effects from parsing are as expected...  -}
spec :: Spec
spec = do
  describe "parseInputDeclarationL" do
    it "should parse input declaration without exceptions" do
      let inputDecl  = input stdin
          (model, _) = execState (parseInputDeclarationL inputDecl) (Model, Pure ())
      model `shouldBe` Model
   -- effects `shouldBe` assignInput stin 
      return ()

  describe "interpretParseInputDeclarationEffects" do
    it "should interpret the input declaration parse result" do
      let inputDecl = input stdin
          (_, effects) = execState (parseInputDeclarationL inputDecl) (Model, Pure ())
      interpretEffectL effects
      return ()


  describe "parseInputApiL" do
    it "should parse start listening input api event without exceptions" do
      let inputApi = requestStartListening
          (model, _) = execState (parseInputApiL inputApi) (Model, Pure ())
      model `shouldBe` Model
   -- effects `shouldBe` ...
      return ()

    it "should parse stop listening input api event without exceptions" do
      let inputApi = requestStopListening
          (model, _) = execState (parseInputApiL inputApi) (Model, Pure ())
      model `shouldBe` Model
   -- effects `shouldBe` ...
      return ()


  describe "parseInputEventL" do
    it "should parse key pressed input event without exceptions" do
      let inputEvent = keyPressed ' '
          (model, effects) = execState (parseInputEventL inputEvent) (Model, Pure ())
      interpretEffectL effects
      model `shouldBe` Model

    it "should parse quit key pressed input event without exceptions" do
      let inputEvent = keyPressed 'q'
          (model, effects) = execState (parseInputEventL inputEvent) (Model, Pure ())
      interpretEffectL effects
      model `shouldBe` Model
