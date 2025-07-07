{-# LANGUAGE GADTs #-}
module ToneMap.Core.App.Language.Event where

import ToneMap.Core.App.Domain ( Error, Model )
import ToneMap.Core.App.Domain.Render ( RenderRequestData(..) )
import ToneMap.Core.Colours.Event ( ColoursEvent )
import ToneMap.Core.Mixtures.Language ( MixturesEvent )
import ToneMap.Core.Pigments.Language.Event ( PigmentsStoreEventL )
import ToneMap.Core.Input.Language.Event
  ( InputDeclarationL, InputApiL, InputEventL )
import qualified ToneMap.Core.Input.Language.Event as Input
import ToneMap.Core.Output.Language.Event
  ( OutputDeclarationL )
import qualified ToneMap.Core.Output.Language.Event as Output
import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

data EventF next
  = ErrorOccurred Error (() -> next)
  | RenderRequest RenderRequestData (() -> next)
  | TerminateAppRequest (() -> next)
  | forall a. ParseInputDeclaration (InputDeclarationL ()) (() -> next)
  | forall a. ParseInputApiEvent (InputApiL ()) (() -> next)
  | forall a. ParseInputEvent    (InputEventL ()) (() -> next)
  | forall a. ParseOutputDeclaration (OutputDeclarationL ()) (() -> next)
--  | forall a. ParseColoursEvent  (ColourEvent   a) (a -> next)
--  | forall a. ParseMixturesEvent (MixturesEvent a) (a -> next)
  | forall a. ParsePigmentsStoreEvent (PigmentsStoreEventL ()) (() -> next)

instance Functor EventF where
  fmap g (ErrorOccurred err next) = ErrorOccurred err (g . next)
  fmap g (RenderRequest rd next) = RenderRequest rd (g . next)
  fmap g (TerminateAppRequest next) = TerminateAppRequest (g . next)
  fmap g (ParseInputDeclaration script next) = ParseInputDeclaration script (g . next)
  fmap g (ParseInputApiEvent script next) = ParseInputApiEvent script (g . next)
  fmap g (ParseInputEvent script next) = ParseInputEvent script (g . next)
--  fmap g (ParseColoursEvent  script next) = ParseColoursEvent  script (g . next)
--  fmap g (ParseMixturesEvent script next) = ParseMixturesEvent script (g . next)
  fmap g (ParsePigmentsStoreEvent script next) = ParsePigmentsStoreEvent script (g . next)
  
type EventL = Free EventF


-- App Events
errorOccurred :: Error -> EventL ()
errorOccurred err = Free (ErrorOccurred err Pure)

requestRender :: RenderRequestData -> EventL ()
requestRender rd = Free (RenderRequest rd Pure)

terminateAppRequest :: EventL ()
terminateAppRequest = Free (TerminateAppRequest Pure)


-- Input Events
input :: Handle -> EventL ()
input handle
  = Free (ParseInputDeclaration (Input.newInputSource handle) Pure)

requestStartListening :: EventL ()
requestStartListening
  = Free (ParseInputApiEvent Input.startListeningRequest Pure)

requestStopListening :: EventL ()
requestStopListening
  = Free (ParseInputApiEvent Input.stopListeningRequest Pure)

keyPressed :: Char -> EventL ()
keyPressed c = Free (ParseInputEvent (Input.keyPressed c) Pure)


-- Output Events
output :: Handle -> EventL ()
output handle = Free (ParseOutputDeclaration (Output.declareOutput handle) Pure) 
