module ToneMap.Core.App.Language.Parser ( parseEventL ) where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Language.Event ( EventF(..), EventL )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.App.Language.Effect.Scripts
  ( render, terminateApp, throwError )
import qualified ToneMap.Core.Input.Language as Input
import qualified ToneMap.Core.Output.Language as Output
-- import qualified ToneMap.Core.Colours.Parser as Colours
-- import qualified ToneMap.Core.Mixtures.Language as Mixtures
-- import qualified ToneMap.Core.Pigments.Language as Pigments
import Control.Monad.Free ( foldFree )
import Control.Monad.State ( State, get, put )

parseEventL :: EventL a -> State (Model, EffectL ()) a
parseEventL = foldFree parseEventF 

parseEventF :: EventF a -> State (Model, EffectL ()) a
parseEventF (ErrorOccurred err next) = do
  (model, effects) <- get
  put (model, effects >> throwError err)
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

{- ParseOutputDeclaration (OutputDeclarationL a) (a -> next)
   ParseColoursEvent  (ColourEvent   a) (a -> next)
   ParseMixturesEvent (MixturesEvent a) (a -> next)
   ParsePigmentsStoreApiEvent (PigmentsStoreApiL a) (a -> next)
-}

{-
parse model effects (Free (ParseOutputDeclaration script next))
  = let (model', effects') = Output.parseOutputDeclaration model effects script
    in  parse model' effects' (next ()) 

parse model effects (Free (ParsePigmentsStoreApiEvent script next))
  = let (model', effects') = Pigments.parsePigmentsStoreApi model effects script
    in  parse model' effects' (next ()) 
-}
