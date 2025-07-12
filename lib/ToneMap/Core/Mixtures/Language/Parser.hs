module ToneMap.Core.Mixtures.Language.Parser where

import ToneMap.Core.App.Domain.Model ( Model )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.Mixtures.Language.Event
  ( MixturesStoreDeclarationL
  , MixturesStoreDeclarationF(..)
  , MixturesStoreApiL
  , MixturesStoreApiF(..)
  , MixturesStoreEventL
  , MixturesStoreEventF(..) )
import Control.Monad.Free ( foldFree )
import Control.Monad.State ( State )

parseMixturesStoreDeclarationL :: MixturesStoreDeclarationL a -> State (Model, EffectL ()) a
parseMixturesStoreDeclarationL = foldFree parseMixturesStoreDeclarationF

parseMixturesStoreDeclarationF :: MixturesStoreDeclarationF a -> State (Model, EffectL ()) a
parseMixturesStoreDeclarationF (DeclareStore schema next) = do
  return (next ())
  

parseMixturesStoreApiL :: MixturesStoreApiL a -> State (Model, EffectL ()) a
parseMixturesStoreApiL = foldFree parseMixturesStoreApiF

parseMixturesStoreApiF :: MixturesStoreApiF a -> State (Model, EffectL ()) a
parseMixturesStoreApiF (LoadMixturesRequest next) = do
  return (next ())
  
parseMixturesStoreApiF (LoadMixtureRequest mid next) = do
  return (next ())
  
parseMixturesStoreApiF (StoreMixtureRequest mid m next) = do
  return (next ())


parseMixturesStoreEventL :: MixturesStoreEventL a -> State (Model, EffectL ()) a
parseMixturesStoreEventL = foldFree parseMixturesStoreEventF

parseMixturesStoreEventF :: MixturesStoreEventF a -> State (Model, EffectL ()) a
parseMixturesStoreEventF (MixturesLoaded ms next) = do
  return (next ())

parseMixturesStoreEventF (LoadMixturesFailure err next) = do
  return (next ())

parseMixturesStoreEventF (MixtureLoaded mid m next) = do
  return (next ())

parseMixturesStoreEventF (LoadMixtureFailure mid err next) = do
  return (next ())

parseMixturesStoreEventF (MixtureStored mid m next) = do
  return (next ())

parseMixturesStoreEventF (StoreMixtureFailure mid m err next) = do
  return (next ())
