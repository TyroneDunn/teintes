{-# LANGUAGE GADTs #-}
module ToneMap.Core.App.Language.Event where

import ToneMap.Core.App.Domain ( Error, Model )
import ToneMap.Core.App.Domain.Render ( RenderRequestData(..) )
import ToneMap.Core.Colours.Event ( ColoursEvent )
import ToneMap.Core.Mixtures.Language ( MixturesEvent )
import ToneMap.Core.Pigments.Language.Event ( PigmentsStoreEventL )
import ToneMap.Core.Input.Language.Event ( InputEventL )
import qualified ToneMap.Core.Input.Language.Event as Input
import Control.Monad.Free ( Free(..) )

data EventF next
  = ErrorOccurred Error (() -> next)
  | RequestRender RenderRequestData (() -> next)
  | TerminateAppRequested (() -> next)
  | forall a. ParseInputEvent    (InputEventL ()) (() -> next)
--  | forall a. ParseOutputEvent   (OutputEvent   a) (a -> next)
--  | forall a. ParseColoursEvent  (ColourEvent   a) (a -> next)
--  | forall a. ParseMixturesEvent (MixturesEvent a) (a -> next)
  | forall a. ParsePigmentsStoreEvent (PigmentsStoreEventL ()) (() -> next)

instance Functor EventF where
  fmap g (ErrorOccurred err next) = ErrorOccurred err (g . next)
  fmap g (RequestRender rd next) = RequestRender rd (g . next)
  fmap g (TerminateAppRequested next) = TerminateAppRequested (g . next)
  fmap g (ParseInputEvent script next) = ParseInputEvent script (g . next)
--  fmap g (ParseOutputEvent   script next) = ParseOutputEvent   script (g . next)
--  fmap g (ParseColoursEvent  script next) = ParseColoursEvent  script (g . next)
--  fmap g (ParseMixturesEvent script next) = ParseMixturesEvent script (g . next)
  fmap g (ParsePigmentsStoreEvent script next) = ParsePigmentsStoreEvent script (g . next)
  
type EventL = Free EventF


errorOccurred :: Error -> EventL ()
errorOccurred err = Free (ErrorOccurred err Pure)

requestRender :: RenderRequestData -> EventL ()
requestRender rd = Free (RequestRender rd Pure)

terminateAppRequested :: EventL ()
terminateAppRequested = Free (TerminateAppRequested Pure)

keyPressed :: Char -> EventL ()
keyPressed c = Free (ParseInputEvent (Input.keyPressed c) Pure)
-- Input Events
-- keyPresssed
