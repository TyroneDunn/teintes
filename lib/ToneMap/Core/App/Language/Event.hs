{-# LANGUAGE GADTs #-}
module ToneMap.Core.App.Language.Event where

import ToneMap.Core.App.Domain ( Error, Model )
import ToneMap.Core.App.Domain.Render ( RenderRequestData(..) )
import ToneMap.Core.App.Language.Effect ( Effect )
import ToneMap.Core.Colours.Event ( ColoursEvent )
import ToneMap.Core.Mixtures.Event ( MixturesEvent )
import ToneMap.Core.Pigments.Language.Event ( PigmentsEvent )
import ToneMap.Core.Input.Language.Event ( InputEventL )
import Control.Monad.Free ( Free(..) )

data AppEvent next
  = ErrorOccurred Error (() -> next)
  | RequestRender RenderRequestData (() -> next)
  | forall a. ParseInputEvent    (InputEventL ()) (() -> next)
--  | forall a. ParseOutputEvent   (OutputEvent   a) (a -> next)
--  | forall a. ParsePigmentsEvent (PigmentsEvent a) (a -> next)
--  | forall a. ParseMixturesEvent (MixturesEvent a) (a -> next)
--  | forall a. ParseColoursEvent  (ColourEvent   a) (a -> next)

instance Functor AppEvent where
  fmap g (ErrorOccurred      err    next) = ErrorOccurred      err    (g . next)
  fmap g (RequestRender      rd     next) = RequestRender      rd     (g . next)
  fmap g (ParseInputEvent    script next) = ParseInputEvent    script (g . next)
--  fmap g (ParseOutputEvent   script next) = ParseOutputEvent   script (g . next)
--  fmap g (ParseColoursEvent  script next) = ParseColoursEvent  script (g . next)
--  fmap g (ParseMixturesEvent script next) = ParseMixturesEvent script (g . next)
--  fmap g (ParsePigmentsEvent script next) = ParsePigmentsEvent script (g . next)
  
type Event = Free AppEvent


errorOccurred :: Error -> Event ()
errorOccurred err = Free (ErrorOccurred err Pure)

requestRender :: RenderRequestData -> Event ()
requestRender rd = Free (RequestRender rd Pure)
