module ToneMap.Core.App.Language.Parser ( parseEventL ) where

import ToneMap.Core.App.Domain ( Model, RenderRequestData(..) )
import ToneMap.Core.App.Language.Event ( EventL, EventF(..) )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.App.Language.Effect.Scripts ( putView, render, terminateApp, throwError )
import qualified ToneMap.Core.Input.Language as Input
import qualified ToneMap.Core.Output.Language as Output
import qualified ToneMap.Core.Colours.Language as Colours
import qualified ToneMap.Core.Mixtures.Language as Mixtures
import qualified ToneMap.Core.Pigments.Language as Pigments
import Control.Monad.Free ( foldFree )
import Control.Monad.State ( State, get, put )

parseEventL :: EventL a -> State (Model, EffectL ()) a
parseEventL = foldFree parseEventF 

parseEventF :: EventF a -> State (Model, EffectL ()) a
parseEventF (ErrorOccurred err next) = do
  (model, effects) <- get
  put (model, effects >> throwError err)
  return (next ())

parseEventF (RenderRequest (RenderView view) next) = do
  (model, effects) <- get
  put (model, effects >> putView view)
  return (next ())

parseEventF (RenderRequest rd next) = do
  (model, effects) <- get
  put (model, effects >> render rd)
  return (next ())

parseEventF (TerminateAppRequest next) = do
  (model, effects) <- get
  put (model, effects >> terminateApp)
  return (next ())


parseEventF (ParseInputDeclaration inputDeclL next) = do
  result <- Input.parseInputDeclarationL inputDeclL
  return (next result)

parseEventF (ParseInputApiEvent inputApiL next) = do
  result <- Input.parseInputApiL inputApiL
  return (next result)

parseEventF (ParseInputEvent inputEventL next) = do
  result <- Input.parseInputEventL inputEventL
  return (next result)



parseEventF (ParseOutputDeclaration outputDeclL next) = do
  result <- Output.parseOutputDeclarationL outputDeclL
  return (next result)



parseEventF (ParseColoursStoreDeclaration script next) = do
  result <- Colours.parseColoursStoreDeclarationL script
  return (next result)  

parseEventF (ParseColoursStoreApiEvent script next) = do
  result <- Colours.parseColoursStoreApiL script
  return (next result)  

parseEventF (ParseColoursStoreEvent script next) = do
  result <- Colours.parseColoursStoreEventL script
  return (next result)  



parseEventF (ParseMixturesStoreDeclaration script next) = do
  result <- Mixtures.parseMixturesStoreDeclarationL script
  return (next result)  

parseEventF (ParseMixturesStoreApiEvent script next) = do
  result <- Mixtures.parseMixturesStoreApiL script
  return (next result)  

parseEventF (ParseMixturesStoreEvent script next) = do
  result <- Mixtures.parseMixturesStoreEventL script
  return (next result)  



parseEventF (ParsePigmentsStoreDeclaration script next) = do
  result <- Pigments.parsePigmentsStoreDeclarationL script
  return (next result)  

parseEventF (ParsePigmentsStoreApiEvent script next) = do
  result <- Pigments.parsePigmentsStoreApiL script
  return (next result)  

parseEventF (ParsePigmentsStoreEvent script next) = do
  result <- Pigments.parsePigmentsStoreEventL script
  return (next result)  
