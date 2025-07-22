module ToneMap.Core.Pigments.Language.Parser where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.App.Language.Effect.Scripts
  ( initPigmentsStore
  , displayPigment
  , displayPigments
  , savePigment )
import ToneMap.Core.Pigments.Language.Event
  ( PigmentsStoreL
  , PigmentsStoreF(..)
  , PigmentsStoreConfigurationL
  , PigmentsStoreConfigurationF(..)
  , PigmentsStoreApiL
  , PigmentsStoreApiF(..)
  , PigmentsStoreEventL
  , PigmentsStoreEventF(..) )
import Control.Monad.Free ( foldFree )
import Control.Monad.State ( State, get, put )

append :: EffectL () -> State (Model, EffectL ()) ()
append e = do 
  (model, effects) <- get
  put (model, effects >> e)


parsePigmentsStoreL :: PigmentsStoreL a -> State (Model, EffectL ()) a
parsePigmentsStoreL = foldFree parsePigmentsStoreF 

parsePigmentsStoreF :: PigmentsStoreF a -> State (Model, EffectL ()) a
parsePigmentsStoreF (ParsePigmentsStoreConfiguration script next) = do
  result <- parsePigmentsStoreConfigurationL script
  return (next result)

parsePigmentsStoreF (ParsePigmentsStoreApi script next) = do
  result <- parsePigmentsStoreApiL script
  return (next result)

parsePigmentsStoreF (ParsePigmentsStoreEvent script next) = do
  result <- parsePigmentsStoreEventL script
  return (next result)


parsePigmentsStoreConfigurationL :: PigmentsStoreConfigurationL a -> State (Model, EffectL ()) a
parsePigmentsStoreConfigurationL = foldFree parsePigmentsStoreConfigurationF

parsePigmentsStoreConfigurationF :: PigmentsStoreConfigurationF a -> State (Model, EffectL ()) a
parsePigmentsStoreConfigurationF (ConfigStore schema next) = do
  append (initPigmentsStore schema)
  return (next ())


-- TODO - Define pigments store api event parsers 
{-  ModifyPigmentRequest -> (model,[])
    RemovePigmentRequest -> (model,[])
    _ -> (model, [unhandledEvent (PEv event)])  -}
parsePigmentsStoreApiL :: PigmentsStoreApiL a -> State (Model, EffectL ()) a
parsePigmentsStoreApiL = foldFree parsePigmentsStoreApiF

parsePigmentsStoreApiF :: PigmentsStoreApiF a -> State (Model, EffectL ()) a
parsePigmentsStoreApiF (LoadPigmentRequest pid next) = do
  append (displayPigment pid)
  return (next ())
 
parsePigmentsStoreApiF (LoadPigmentsRequest next) = do
  append displayPigments
  return (next ())
 
parsePigmentsStoreApiF (StorePigmentRequest pid pigment next) = do
  append (savePigment pid pigment)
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
