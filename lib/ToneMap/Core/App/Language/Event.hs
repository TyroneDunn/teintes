{-# LANGUAGE GADTs #-}
module ToneMap.Core.App.Language.Event where

import ToneMap.Core.App.Domain ( Error )
import ToneMap.Core.App.Domain.Render ( RenderRequestData(..) )
-- import ToneMap.Core.Colours.Event ( ColoursEvent )
-- import ToneMap.Core.Mixtures.Language ( MixturesEvent )
import ToneMap.Core.Pigments.Language.Event ( PigmentsStoreApiL )
import ToneMap.Core.Input.Language.Event ( InputDeclarationL, InputApiL, InputEventL )
import qualified ToneMap.Core.Input.Language.Event as Input
import ToneMap.Core.Output.Language.Event ( OutputDeclarationL )
import qualified ToneMap.Core.Output.Language.Event as Output
import ToneMap.Core.Pigments.Language.Event ( PigmentsStoreDeclarationL, PigmentsStoreApiL )
import qualified ToneMap.Core.Pigments.Language.Event as Pigments

import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

data EventF next
  = ErrorOccurred Error (() -> next)
  | RenderRequest RenderRequestData (() -> next)
  | TerminateAppRequest (() -> next)
  | forall a. ParseInputDeclaration  (InputDeclarationL a) (a -> next)
  | forall a. ParseInputApiEvent     (InputApiL a) (a -> next)
  | forall a. ParseInputEvent        (InputEventL a) (a -> next)
  | forall a. ParseOutputDeclaration (OutputDeclarationL a) (a -> next)
--  | forall a. ParseColoursStoreDeclaration  (ColoursStoreDeclaration a) (a -> next)
--  | forall a. ParseColoursStoreApiEvent  (ColoursStoreApiEvent a) (a -> next)
--  | forall a. ParseMixturesStoreDeclaration (MixturesStoreDeclaration a) (a -> next)
--  | forall a. ParseMixturesStoreEvent (MixturesStoreApiEvent a) (a -> next)
  | forall a. ParsePigmentsStoreDeclaration (PigmentsStoreDeclarationL a) (a -> next)
  | forall a. ParsePigmentsStoreApiEvent (PigmentsStoreApiL a) (a -> next)

instance Functor EventF where
  fmap g (ErrorOccurred err next)             = ErrorOccurred err (g . next)
  fmap g (RenderRequest rd next)              = RenderRequest rd (g . next)
  fmap g (TerminateAppRequest next)           = TerminateAppRequest (g . next)
  fmap g (ParseInputDeclaration script next)  = ParseInputDeclaration script (g . next)
  fmap g (ParseInputApiEvent script next)     = ParseInputApiEvent script (g . next)
  fmap g (ParseInputEvent script next)        = ParseInputEvent script (g . next)
  fmap g (ParseOutputDeclaration script next) = ParseOutputDeclaration script (g . next)
--  fmap g (ParseColoursEvent  script next) = ParseColoursEvent  script (g . next)
--  fmap g (ParseMixturesEvent script next) = ParseMixturesEvent script (g . next)
  fmap g (ParsePigmentsStoreDeclaration script next) = ParsePigmentsStoreDeclaration script (g . next)
  fmap g (ParsePigmentsStoreApiEvent script next) = ParsePigmentsStoreApiEvent script (g . next)
  
type EventL = Free EventF

parseInputDecl :: InputDeclarationL () -> EventL ()
parseInputDecl script = Free (ParseInputDeclaration script Pure)

parseInputApi :: InputApiL () -> EventL ()
parseInputApi script = Free (ParseInputApiEvent script Pure)

parseInputEvent :: InputEventL () -> EventL ()
parseInputEvent script = Free (ParseInputEvent script Pure)

parseOutputDecl :: OutputDeclarationL () -> EventL ()
parseOutputDecl script = Free (ParseOutputDeclaration script Pure)

parsePigmentsStoreApiEvent :: PigmentsStoreApiL () -> EventL ()
parsePigmentsStoreApiEvent script = Free (ParsePigmentsStoreApiEvent script Pure)




-- App Events
errorOccurred :: Error -> EventL ()
errorOccurred err = Free (ErrorOccurred err Pure)

requestRender :: RenderRequestData -> EventL ()
requestRender rd = Free (RenderRequest rd Pure)

requestTerminateApp :: EventL ()
requestTerminateApp = Free (TerminateAppRequest Pure)


-- Input Events
input :: Handle -> EventL ()
input handle = parseInputDecl (Input.input handle)

requestStartListening :: EventL ()
requestStartListening = parseInputApi Input.startListeningRequest

requestStopListening :: EventL ()
requestStopListening = parseInputApi Input.stopListeningRequest

keyPressed :: Char -> EventL ()
keyPressed c = parseInputEvent (Input.keyPressed c)


-- Output Events
output :: Handle -> EventL ()
output handle = parseOutputDecl (Output.declareOutput handle)
