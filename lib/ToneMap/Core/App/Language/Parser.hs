module ToneMap.Core.App.Language.Parser ( parse ) where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Domain.Render
import ToneMap.Core.App.Language.Event ( EventF(..), EventL(..) )
import ToneMap.Core.App.Language.Effect ( EffectL(..), render, throwError, unhandledEvent )
import qualified ToneMap.Core.Input.Language.Parser as Input
import qualified ToneMap.Core.Colours.Parser as CI
import qualified ToneMap.Core.Mixtures.Parser as MI
import qualified ToneMap.Core.Pigments.Language.Parser as PP
import ToneMap.Core.Input.Language.Event
import Control.Monad.Free ( Free(..), foldFree )
import Control.Monad.Identity


{- TODO
Attempt to descend language continuation using foldFree.
-}
parse :: Model -> EffectL () -> EventL () -> (Model, EffectL ())
parse model effects (Pure _)
  = (model, effects)

parse model effects (Free (ErrorOccurred err next))
  = parse model (effects >> throwError err) (next ())

parse model effects (Free (RequestRender rd next))
  = parse model (effects >> render rd) (next ())

parse model effects (Free (ParseInputEvent script next))
  = let (model', effects') = Input.parseInputEvent model effects script
    in  parse model' effects' (next ()) 
