module Teintes.Core.App.Language.Parser ( parseEventL ) where

import Teintes.Core.App.Domain ( Model )
import Teintes.Core.App.Language.Event ( EventL, EventF(..) )
import Teintes.Core.App.Language.Effect ( EffectL )
import Teintes.Core.App.Language.Effect.Scripts ( terminateApp, throwError )
import Teintes.Core.Colours.Language ( parseColoursStoreL )
import Teintes.Core.Mixtures.Language ( parseMixturesStoreL )
import Teintes.Core.Pigments.Language ( parsePigmentsStoreL )
import Control.Monad.Free ( foldFree )
import Control.Monad.State ( State, get, put )

append :: EffectL () -> State (Model, EffectL ()) ()
append e = do 
  (model, effects) <- get
  put (model, effects >> e)


parseEventL :: EventL a -> State (Model, EffectL ()) a
parseEventL = foldFree parseEventF

parseEventF :: EventF a -> State (Model, EffectL ()) a
parseEventF (ErrorOccurred err next) = do
  append (throwError err)
  return (next ())

parseEventF (TerminateAppRequest next) = do
  append (terminateApp)
  return (next ())

parseEventF (ParseColoursStore script next) = do
  result <- parseColoursStoreL script
  return (next result)  

parseEventF (ParseMixturesStore script next) = do
  result <- parseMixturesStoreL script
  return (next result)  

parseEventF (ParsePigmentsStore script next) = do
  result <- parsePigmentsStoreL script
  return (next result)
