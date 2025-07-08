module ToneMap.Core.App.Language.Parser ( parse ) where

import ToneMap.Core.App.Domain ( Model )
import ToneMap.Core.App.Language.Event ( EventF(..), EventL )
import ToneMap.Core.App.Language.Effect ( EffectL )
import ToneMap.Core.App.Language.Effect.Scripts
  ( empty, render, terminateApp, throwError )
import qualified ToneMap.Core.Input.Language as Input
import qualified ToneMap.Core.Output.Language as Output
-- import qualified ToneMap.Core.Colours.Parser as CI
-- import qualified ToneMap.Core.Mixtures.Language as Mixtures
import qualified ToneMap.Core.Pigments.Language as Pigments
import Control.Monad.Free ( Free(..) )

parse :: Model -> EffectL a -> EventL () -> (Model, EffectL ())
parse model effects (Pure _) = (model, effects >> empty )

parse model effects (Free (ErrorOccurred err next))
  = parse model (effects >> throwError err) (next ())

parse model effects (Free (RenderRequest rd next))
  = parse model (effects >> render rd) (next ())

parse model effects (Free (TerminateAppRequest next))
  = parse model (effects >> terminateApp) (next ())

parse model effects (Free (ParseInputDeclaration script next))
  = let (model', effects') = Input.parseInputDeclaration model effects script
    in  parse model' effects' (next ()) 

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
