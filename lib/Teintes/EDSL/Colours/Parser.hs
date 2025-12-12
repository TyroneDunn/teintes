module Teintes.EDSL.Colours.Parser where

import Teintes.EDSL.App.Effect
import Teintes.EDSL.App.Effect.Scripts
import Teintes.EDSL.Colours.Event
import Control.Monad.Free ( foldFree )
import Control.Monad.State ( State, get, put )

parseColoursStoreL :: ColoursStoreL a -> State (EffectL ()) a
parseColoursStoreL = foldFree parseColoursStoreF 

parseColoursStoreF :: ColoursStoreF a -> State (EffectL ()) a
parseColoursStoreF (ParseColoursStoreApi script next) = do
  result <- parseColoursStoreApiL script
  return (next result)

parseColoursStoreApiL :: ColoursStoreApiL a -> State (EffectL ()) a
parseColoursStoreApiL = foldFree parseColoursStoreApiF

parseColoursStoreApiF :: ColoursStoreApiF a -> State (EffectL ()) a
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

append :: EffectL () -> State (EffectL ()) ()
append e = do 
  effects <- get
  put (effects >> e)
