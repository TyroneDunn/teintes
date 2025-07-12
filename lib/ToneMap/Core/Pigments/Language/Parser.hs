module ToneMap.Core.Pigments.Language.Parser where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.App.Language.Effect.Scripts
  ( initPigmentsStore
  , displayPigment
  , displayPigments
  , savePigment )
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


-- TODO - Define pigments store api event parsers 
{-  ModifyPigmentRequest -> (model,[])
    RemovePigmentRequest -> (model,[])
    _ -> (model, [unhandledEvent (PEv event)])  -}
parsePigmentsStoreApiL :: PigmentsStoreApiL a -> State (Model, EffectL ()) a
parsePigmentsStoreApiL = foldFree parsePigmentsStoreApiF

parsePigmentsStoreApiF :: PigmentsStoreApiF a -> State (Model, EffectL ()) a
parsePigmentsStoreApiF (LoadPigmentRequest pid next) = do
  (model, effects) <- get
  put (model, effects >> displayPigment pid)
  return (next ())
 
parsePigmentsStoreApiF (LoadPigmentsRequest next) = do
  (model, effects) <- get
  put (model, effects >> displayPigments)
  return (next ())
 
parsePigmentsStoreApiF (StorePigmentRequest pid pigment next) = do
  (model, effects) <- get
  put (model, effects >> savePigment pid pigment)
  return (next ())


-- TODO - Define pigments store event parsers
parsePigmentsStoreEventL :: PigmentsStoreEventL a -> State (Model, EffectL ()) a
parsePigmentsStoreEventL = foldFree parsePigmentsStoreEventF

parsePigmentsStoreEventF :: PigmentsStoreEventF a -> State (Model, EffectL ()) a
parsePigmentsStoreEventF (PigmentLoaded _pid _pigment next) = do
  return (next ())

parsePigmentsStoreEventF (LoadPigmentFailure _pid _err next) = do
  return (next ())

parsePigmentsStoreEventF (PigmentsLoaded _pigments next) = do
  return (next ())

parsePigmentsStoreEventF (LoadPigmentsFailure _err next) = do
  return (next ())

parsePigmentsStoreEventF (PigmentStored _pid _pigment next) = do
  return (next ())

parsePigmentsStoreEventF (StorePigmentFailure _pid _pigment _error next) = do
  return (next ())
