module ToneMap.Core.App.Language.Parser ( parseEventL ) where

import ToneMap.Core.App.Domain ( Model, RenderRequestData(..) )
import ToneMap.Core.App.Language.Event ( EventL, EventF(..) )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.App.Language.Effect.Scripts
  ( putView, render, terminateApp, throwError )
import ToneMap.Core.Input.Language ( parseInputL )
import ToneMap.Core.Output.Language ( parseOutputL )
import ToneMap.Core.Colours.Language ( parseColoursStoreL )
import ToneMap.Core.Mixtures.Language ( parseMixturesStoreL )
import ToneMap.Core.Pigments.Language ( parsePigmentsStoreL )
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

parseEventF (RenderRequest (RenderView view) next) = do
  append (putView view)
  return (next ())

parseEventF (RenderRequest rd next) = do
  append (render rd)
  return (next ())

parseEventF (TerminateAppRequest next) = do
  append (terminateApp)
  return (next ())

parseEventF (ParseInput script next) = do
  result <- parseInputL script
  return (next result)

parseEventF (ParseOutput script next) = do
  result <- parseOutputL script
  return (next result)

parseEventF (ParseColoursStore script next) = do
  result <- parseColoursStoreL script
  return (next result)  

parseEventF (ParseMixturesStore script next) = do
  result <- parseMixturesStoreL script
  return (next result)  

parseEventF (ParsePigmentsStore script next) = do
  result <- parsePigmentsStoreL script
  return (next result)
