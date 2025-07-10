module ToneMap.Core.Pigments.Language.Parser where

import ToneMap.Core.App.Domain ( ID, Model )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.App.Language.Effect.Scripts
  ( loadPutPigment, loadPutPigments )
import ToneMap.Core.Pigments.Language.Event
  ( PigmentsStoreDeclarationL
  , PigmentsStoreDeclarationF(..)
  , PigmentsStoreApiL
  , PigmentsStoreApiF(..) )
import Control.Monad.Free ( Free(..), foldFree )
import Control.Monad.State ( State, get, put )

parsePigmentsStoreDeclarationL :: PigmentsStoreDeclarationL a -> State (Model, EffectL ()) a
parsePigmentsStoreDeclarationL = foldFree parsePigmentsStoreDeclarationF

parsePigmentsStoreDeclarationF :: PigmentsStoreDeclarationF a -> State (Model, EffectL ()) a
parsePigmentsStoreDeclarationF (DeclareStore schema next) = do
  (model, effects) <- get
  put (model, effects ) -- TODO - append init pigment store effect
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

-- TODO - Define pigments store api event parsers 
{-  AddPigmentRequest    -> (model,[])
    ModifyPigmentRequest -> (model,[])
    RemovePigmentRequest -> (model,[])
    _ -> (model, [unhandledEvent (PEv event)])  -}
