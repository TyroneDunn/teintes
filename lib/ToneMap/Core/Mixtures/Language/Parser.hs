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
parseMixturesStoreDeclarationF (DeclareStore _schema next) = do
  return (next ())
  

parseMixturesStoreApiL :: MixturesStoreApiL a -> State (Model, EffectL ()) a
parseMixturesStoreApiL = foldFree parseMixturesStoreApiF

parseMixturesStoreApiF :: MixturesStoreApiF a -> State (Model, EffectL ()) a
parseMixturesStoreApiF (LoadMixturesRequest next) = do
  return (next ())
  
parseMixturesStoreApiF (LoadMixtureRequest _mid next) = do
  return (next ())
  
parseMixturesStoreApiF (StoreMixtureRequest _mid _mixture next) = do
  return (next ())


parseMixturesStoreEventL :: MixturesStoreEventL a -> State (Model, EffectL ()) a
parseMixturesStoreEventL = foldFree parseMixturesStoreEventF

parseMixturesStoreEventF :: MixturesStoreEventF a -> State (Model, EffectL ()) a
parseMixturesStoreEventF (MixturesLoaded _ms next) = do
  return (next ())

parseMixturesStoreEventF (LoadMixturesFailure _err next) = do
  return (next ())

parseMixturesStoreEventF (MixtureLoaded _mid _mixture next) = do
  return (next ())

parseMixturesStoreEventF (LoadMixtureFailure _mid _err next) = do
  return (next ())

parseMixturesStoreEventF (MixtureStored _mid _mixture next) = do
  return (next ())

parseMixturesStoreEventF (StoreMixtureFailure _mid _mixture _err next) = do
  return (next ())
