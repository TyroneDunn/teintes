{-# LANGUAGE BlockArguments #-}
module Spec.Core.Pigments.LanguageSpec where

import ToneMap.Core.App.Domain ( Model(..), mkID )
import ToneMap.Core.Pigments.Domain ( Pigment(..) )
import ToneMap.Core.Pigments.Language
  ( parsePigmentsStoreDeclarationL
  , parsePigmentsStoreApiL
  , parsePigmentsStoreEventL
  , declarePigmentsFileStore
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
  describe "parsePigmentsStoreDeclarationL" do
    it "should parse pigments store declaration without exceptions" do
      let pigmentsStoreDecl = declarePigmentsFileStore ""
          (model, _) = execState
                         (parsePigmentsStoreDeclarationL pigmentsStoreDecl)
                         (Model, Pure ())
      model `shouldBe` Model
      return ()

  describe "parsePigmentsStoreApiL" do
    it "should parse request load pigment pigments store api event without exceptions" do
      let epid = mkID "stub"
      case epid of
        Left _ -> return () -- TODO - Fail test
        Right pid -> do
          let pigmentsStoreApi = requestLoadPigment pid
              (model, _) = execState
                             (parsePigmentsStoreApiL pigmentsStoreApi)
                             (Model, Pure ())
          model `shouldBe` Model

    it "should parse pigments store api event without exceptions" do
      let pigmentsStoreApi = requestLoadPigments
          (model, _) = execState
                         (parsePigmentsStoreApiL pigmentsStoreApi)
                         (Model, Pure ())
      model `shouldBe` Model
      return ()

  describe "parsePigmentsStoreEventL" do
    it "should parse pigments store events without exceptions" do
      let stubId = mkID "stub"
          stubPigment = Pigment "" "" "" ""
      case stubId of
        Left _ -> return ()  -- TODO - fail test
        Right id -> do
          let (model, _) = execState
                             (parsePigmentsStoreEventL (pigmentLoaded id stubPigment))
                             (Model, Pure ())
          model `shouldBe` Model
          return ()


  describe "interpretPigmentsDeclarationEffects" do
    it "should interpret the pigments declaration parse result" do
      let pigmentsStoreDecl = declarePigmentsFileStore ""
          (_, effects) = execState (parsePigmentsStoreDeclarationL pigmentsStoreDecl) (Model, Pure ())
      interpretEffectL effects
      return ()
