module ToneMap.Core.App.Language.Parser ( parse ) where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Domain.Render
import ToneMap.Core.App.Language.Event
import ToneMap.Core.App.Language.Effect ( Effect(..), render, throwError, unhandledEvent )
import qualified ToneMap.Core.Input.Language.Parser as Input
import qualified ToneMap.Core.Colours.Parser as CI
import qualified ToneMap.Core.Mixtures.Parser as MI
import qualified ToneMap.Core.Pigments.Language.Parser as PP
import ToneMap.Core.Input.Language.Event
import Control.Monad.Free ( Free(..), foldFree )
import Control.Monad.Identity


parse :: Model -> Effect () -> Event () -> (Model, Effect ())
parse model acc (Pure _)
  = (model,acc)

parse model acc (Free (ErrorOccurred err next))
  = parse model (acc >> throwError err) (next ())

parse model acc (Free (RequestRender rd next))
  = parse model (acc >> render rd) (next ())

parse model acc (Free (ParseInputEvent script next))
  = Input.parseInputEvent model acc script

{-  
parseOutputEvent :: Model -> Effect () -> OutputEvent () -> ParseResult
parseOutputEvent model prev (Free (SomeOutputEvent x next))
  = (model, prev)
-}
