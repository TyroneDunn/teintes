{-# LANGUAGE BlockArguments #-}
module Spec.Core.Input.LanguageSpec where

import ToneMap.Core.App ( Model(..) )
import ToneMap.Core.Input.Language
  ( configInput
  , keyPressed
  , parseInputConfigurationL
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
  describe "parseInputConfigurationL" do
    it "should parse input configuration without exceptions" do
      let inputConfig = configInput stdin
          (model, _)  = execState (parseInputConfigurationL inputConfig) initialState
      model `shouldBe` Model
   -- effects `shouldBe` assignInput stin 
      return ()

  describe "interpretParseInputConfigurationEffects" do
    it "should interpret the input configuration parse result" do
      let inputConfig  = configInput stdin
          (_, effects) = execState (parseInputConfigurationL inputConfig) initialState
      interpretEffectL effects
      return ()


  describe "parseInputApiL" do
    it "should parse start listening input api event without exceptions" do
      let inputApi = requestStartListening
          (model, _) = execState (parseInputApiL inputApi) initialState
      model `shouldBe` Model
   -- effects `shouldBe` ...
      return ()

    it "should parse stop listening input api event without exceptions" do
      let inputApi = requestStopListening
          (model, _) = execState (parseInputApiL inputApi) initialState
      model `shouldBe` Model
   -- effects `shouldBe` ...
      return ()


  describe "parseInputEventL" do
    it "should parse key pressed input event without exceptions" do
      let inputEvent = keyPressed ' '
          (model, effects) = execState (parseInputEventL inputEvent) initialState
      interpretEffectL effects
      model `shouldBe` Model

    it "should parse quit key pressed input event without exceptions" do
      let inputEvent = keyPressed 'q'
          (model, effects) = execState (parseInputEventL inputEvent) initialState
      interpretEffectL effects
      model `shouldBe` Model

    where
      initialState = (Model, Pure ())
