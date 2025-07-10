module ToneMap.Core.App.Language.Parser ( parseEventL ) where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Language.Event ( EventF(..), EventL )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.App.Language.Effect.Scripts
  ( empty, render, terminateApp, throwError )
import ToneMap.Core.Input.Language (  )
import qualified ToneMap.Core.Input.Language as Input
-- import qualified ToneMap.Core.Output.Language as Output
-- import qualified ToneMap.Core.Colours.Parser as CI
-- import qualified ToneMap.Core.Mixtures.Language as Mixtures
-- import qualified ToneMap.Core.Pigments.Language as Pigments
import Control.Monad.Free ( Free(..), foldFree )
import Control.Monad.State

{- Note
I feel I should be using the next function in order to return a Free type
and continue free folding...
I don't exactly want scripts to explicitly know their Effect results and
so I hesitatant to add effects to the result of events.

TODO - Determine a folding method on scripts
-}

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

{-
  | forall a. ParseInputDeclaration  (InputDeclarationL a) (a -> next)
  | forall a. ParseInputApiEvent     (InputApiL a) (a -> next)
  | forall a. ParseInputEvent        (InputEventL a) (a -> next)
  | forall a. ParseOutputDeclaration (OutputDeclarationL a) (a -> next)
--  | forall a. ParseColoursEvent  (ColourEvent   a) (a -> next)
--  | forall a. ParseMixturesEvent (MixturesEvent a) (a -> next)
  | forall a. ParsePigmentsStoreApiEvent (PigmentsStoreApiL a) (a -> next)
-}

{-
parse model effects (Free (ParseInputApiEvent script next))
  = let (model', effects') = Input.parseInputApi model effects script
    in  parse model' effects' (next ()) 

parse model effects (Free (ParseInputEvent script next))
  = let (model', effects') = Input.parseInputEvent model effects script
    in  parse model' effects' (next ()) 

parse model effects (Free (ParseOutputDeclaration script next))
  = let (model', effects') = Output.parseOutputDeclaration model effects script
    in  parse model' effects' (next ()) 

parse model effects (Free (ParsePigmentsStoreApiEvent script next))
  = let (model', effects') = Pigments.parsePigmentsStoreApi model effects script
    in  parse model' effects' (next ()) 
-}
