module ToneMap.Interpreter.Interpreter where

import ToneMap.Core.App.Domain.Render ( RenderRequestData(RenderError) )
import ToneMap.Core.App.Language.Event ( requestRender )
import ToneMap.Core.App.Language.Effect ( EffectL(..), EffectF(..) )
import ToneMap.Interpreter.Runtime ( Runtime(..) )
import ToneMap.Interpreter.Input.Interpreter ( runInputDefinition, runInputControl )
import ToneMap.Interpreter.CliOutput.Interpreter ( runOutputDefinition, runOutputControl )
import ToneMap.Interpreter.Pigments.Interpreter ( runPigmentsStoreEffect )
import Control.Monad.Free ( foldFree )
import Control.Concurrent.Chan ( writeChan )

interpretScript :: Runtime -> EffectL a -> IO a
interpretScript runtime (EffectL script) =
  foldFree (interpretAppEffect runtime) script

interpretAppEffect :: Runtime -> EffectF a -> IO a

interpretAppEffect
  (Runtime eventChan _)
  (ThrowError err next) = do
    -- writeChan eventChan (requestRender (RenderError err))
    pure (next ())

interpretAppEffect
  (Runtime eventChan _)
  (Render rd next) = do
    -- writeChan eventChan (requestRender rd)
    pure (next ())

interpretAppEffect
  runtime
  (EvalInputDefinition effect next) = do
    result <- runInputDefinition runtime effect
    pure (next result)

interpretAppEffect
  runtime
  (EvalInputControl effect next) = do
    result <- runInputControl runtime effect
    pure (next result)

interpretAppEffect
  runtime
  (EvalOutputDefinition effect next) = do
    result <- runOutputDefinition runtime effect
    pure (next result)

interpretAppEffect
  runtime
  (EvalOutputControl effect next) = do
    result <- runOutputControl runtime effect
    pure (next result)
    
interpretAppEffect
  runtime
  (EvalPigmentsStoreEffect effect next) = do
    result <- runPigmentsStoreEffect runtime effect
    pure (next result)

-- ...
