module ToneMap.Core.Pigments.Language.Parser where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.App.Language.Effect.Scripts
  ( initPigmentsStore, loadPutPigment, loadPutPigments, storePigment )
import ToneMap.Core.Pigments.Language.Event
  ( PigmentsStoreDeclarationL
  , PigmentsStoreDeclarationF(..)
  , PigmentsStoreApiL
  , PigmentsStoreApiF(..)
  , PigmentsStoreEventL
  , PigmentsStoreEventF(..) )
import Control.Monad.Free ( foldFree )
import Control.Monad.State ( State, get, put )

parsePigmentsStoreDeclarationL :: PigmentsStoreDeclarationL a -> State (Model, EffectL ()) a
parsePigmentsStoreDeclarationL = foldFree parsePigmentsStoreDeclarationF

parsePigmentsStoreDeclarationF :: PigmentsStoreDeclarationF a -> State (Model, EffectL ()) a
parsePigmentsStoreDeclarationF (DeclareStore schema next) = do
  (model, effects) <- get
  put (model, effects >> initPigmentsStore schema)
  return (next ())


parsePigmentsStoreApiL :: PigmentsStoreApiL a -> State (Model, EffectL ()) a
parsePigmentsStoreApiL = foldFree parsePigmentsStoreApiF

parsePigmentsStoreApiF :: PigmentsStoreApiF a -> State (Model, EffectL ()) a
parsePigmentsStoreApiF (LoadPigmentRequest pid next) = do
  (model, effects) <- get
  put (model, effects >> loadPutPigment pid)
  return (next ())
 
parsePigmentsStoreApiF (LoadPigmentsRequest next) = do
  (model, effects) <- get
  put (model, effects >> loadPutPigments)
  return (next ())
 
parsePigmentsStoreApiF (StorePigmentRequest pid pigment next) = do
  (model, effects) <- get
  put (model, effects >> storePigment pid pigment)
  return (next ())

-- TODO - Define pigments store api event parsers 
{-  AddPigmentRequest    -> (model,[])
    ModifyPigmentRequest -> (model,[])
    RemovePigmentRequest -> (model,[])
    _ -> (model, [unhandledEvent (PEv event)])  -}

parsePigmentsStoreEventL :: PigmentsStoreEventL a -> State (Model, EffectL ()) a
parsePigmentsStoreEventL = foldFree parsePigmentsStoreEventF

parsePigmentsStoreEventF :: PigmentsStoreEventF a -> State (Model, EffectL ()) a
parsePigmentsStoreEventF (PigmentLoaded pid pigment next) = do
  return (next ())

parsePigmentsStoreEventF (LoadPigmentFailure pid err next) = do
  return (next ())

parsePigmentsStoreEventF (PigmentStored pid pigment next) = do
  return (next ())

parsePigmentsStoreEventF (StorePigmentFailure pid pigment error next) = do
  return (next ())
