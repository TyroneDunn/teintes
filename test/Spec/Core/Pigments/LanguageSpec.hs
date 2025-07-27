{-# LANGUAGE BlockArguments #-}
module Spec.Core.Pigments.LanguageSpec where

import ToneMap.Core.App ( Model(..), mkID )
import ToneMap.Core.Pigments.Domain ( Pigment(..) )
import ToneMap.Core.Pigments.Language
  ( parsePigmentsStoreConfigurationL
  , parsePigmentsStoreApiL
  , parsePigmentsStoreEventL
  , configPigmentsFileStore
  , requestLoadPigments
  , requestLoadPigment
  , pigmentLoaded )
import ToneMap.Croquis.Interpreter ( interpretEffectL )
import Control.Monad.Free ( Free(..) )
import Control.Monad.State ( execState )
import System.IO ( stdin )
import Test.Hspec ( Spec, describe, it, shouldBe )

{- TODO:
Define a method to ensure equality of effects for testing,
ie:  actualEffects `shouldBe` expectedEffects  
-}
spec :: Spec
spec = do
  describe "parsePigmentsStoreConfigurationL" do
    it "should parse pigments store configuration without exceptions" do
      let parse = parsePigmentsStoreConfigurationL pigmentsStoreConfig
          (model, _) = execState parse initialState
      model `shouldBe` Model
      return ()

  describe "parsePigmentsStoreApiL" do
    it "should parse request load pigment pigments store api event without exceptions" do
      let epid = mkID "stub"
      case epid of
        Left _ -> return () -- TODO - Fail test
        Right pid -> do
          let pigmentsStoreApi = requestLoadPigment pid
              parse = parsePigmentsStoreApiL pigmentsStoreApi
              (model, _) = execState parse initialState
          model `shouldBe` Model

    it "should parse pigments store api event without exceptions" do
      let pigmentsStoreApi = requestLoadPigments
          parse = parsePigmentsStoreApiL pigmentsStoreApi
          (model, _) = execState parse initialState
      model `shouldBe` Model
      return ()

  describe "parsePigmentsStoreEventL" do
    it "should parse pigments store events without exceptions" do
      let stubId = mkID "stub"
          stubPigment = Pigment "" "" "" ""
      case stubId of
        Left _ -> return ()  -- TODO - fail test
        Right id -> do
          let parse = parsePigmentsStoreEventL (pigmentLoaded id stubPigment)
              (model, _) = execState parse initialState
          model `shouldBe` Model
          return ()


  describe "interpretPigmentsConfigurationEffects" do
    it "should interpret the pigments configuration parse result" do
      let pigmentsStoreConfig = configPigmentsFileStore ""
          parse = parsePigmentsStoreConfigurationL pigmentsStoreConfig
          (_, effects) = execState parse initialState
      interpretEffectL effects
      return ()

  where
    pigmentsStoreConfig = configPigmentsFileStore ""
    initialState = (Model, Pure ())
