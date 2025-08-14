module Teintes.Core.Colours.Language.Parser where

import Teintes.Core.App.Domain ( Model )
import Teintes.Core.App.Language.Effect ( EffectL )
import Teintes.Core.App.Language.Effect.Scripts
import Teintes.Core.Colours.Language.Event
  ( ColoursStoreL
  , ColoursStoreF(..)
  , ColoursStoreConfigurationL
  , ColoursStoreConfigurationF(..)
  , ColoursStoreApiL
  , ColoursStoreApiF(..)
  , ColoursStoreEventL
  , ColoursStoreEventF(..) )
import Control.Monad.Free ( foldFree )
import Control.Monad.State ( State, get, put )

-- TODO - Complete Implementation


parseColoursStoreL :: ColoursStoreL a -> State (Model, EffectL ()) a
parseColoursStoreL = foldFree parseColoursStoreF 

parseColoursStoreF :: ColoursStoreF a -> State (Model, EffectL ()) a
parseColoursStoreF (ParseColoursStoreConfiguration script next) = do
  result <- parseColoursStoreConfigurationL script
  return (next result)

parseColoursStoreF (ParseColoursStoreApi script next) = do
  result <- parseColoursStoreApiL script
  return (next result)

parseColoursStoreF (ParseColoursStoreEvent script next) = do
  result <- parseColoursStoreEventL script
  return (next result)


parseColoursStoreConfigurationL :: ColoursStoreConfigurationL a -> State (Model, EffectL ()) a
parseColoursStoreConfigurationL = foldFree parseColoursStoreConfigurationF

parseColoursStoreConfigurationF :: ColoursStoreConfigurationF a -> State (Model, EffectL ()) a 
parseColoursStoreConfigurationF (ConfigStore _schema next) = do
  return (next ())


parseColoursStoreApiL :: ColoursStoreApiL a -> State (Model, EffectL ()) a
parseColoursStoreApiL = foldFree parseColoursStoreApiF

parseColoursStoreApiF :: ColoursStoreApiF a -> State (Model, EffectL ()) a
parseColoursStoreApiF (ShowColoursRequest next) = do
  append showColoursWorkflow
  return (next ())

parseColoursStoreApiF (ShowColourRequest cid next) = do
  append (showColourWorkflow cid)
  return (next ())

parseColoursStoreApiF (StoreColourRequest cid c next) = do
  append (addColourWorkflow cid c)
  return (next ())

parseColoursStoreApiF (ModifyColourRequest cid c next) = do
  append (modifyColourWorkflow cid c)
  return (next ())
  
parseColoursStoreApiF (RemoveColourRequest cid next) = do
  append (removeColourWorkflow cid)
  return (next ())


parseColoursStoreEventL :: ColoursStoreEventL a -> State (Model, EffectL ()) a
parseColoursStoreEventL = foldFree parseColoursStoreEventF

parseColoursStoreEventF :: ColoursStoreEventF a -> State (Model, EffectL ()) a
parseColoursStoreEventF (ColoursLoaded _cs next) = do
  return (next ())

parseColoursStoreEventF (LoadColoursFailed _err next) = do
  return (next ())

parseColoursStoreEventF (ColourLoaded _cid _c next) = do
  return (next ())

parseColoursStoreEventF (LoadColourFailed _cid _err next) = do
  return (next ())

parseColoursStoreEventF (ColourStored _cid _c next) = do
  return (next ())

parseColoursStoreEventF (StoreColourFailed _cid _c _err next) = do
  return (next ())


append :: EffectL () -> State (Model, EffectL ()) ()
append e = do 
  (model, effects) <- get
  put (model, effects >> e)
