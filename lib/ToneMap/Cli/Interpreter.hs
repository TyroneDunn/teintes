module ToneMap.Cli.Interpreter where

import ToneMap.Core.App.Domain.Render ( RenderRequestData(RenderError) )
import ToneMap.Core.App.Language.Event ( requestRender )
import ToneMap.Core.App.Language.Effect ( EffectL(..), EffectF(..) )
import ToneMap.Cli.Runtime ( Runtime(..) )
import ToneMap.Cli.Input.Interpreter ( runInputAssignment, runInputControl )
import ToneMap.Cli.CliOutput.Interpreter ( runOutputAssignment, runOutputControl )
import ToneMap.Cli.Pigments.Interpreter ( runPigmentsStoreControl )
import Control.Monad.Free ( foldFree )
import Control.Concurrent.Chan ( writeChan )

interpret :: Runtime -> EffectL a -> IO a
interpret runtime (EffectL script) =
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
  (EvalInputAssignment effect next) = do
    result <- runInputAssignment runtime effect
    pure (next result)

interpretAppEffect
  runtime
  (EvalInputControl effect next) = do
    result <- runInputControl runtime effect
    pure (next result)

interpretAppEffect
  runtime
  (EvalOutputAssignment effect next) = do
    result <- runOutputAssignment runtime effect
    pure (next result)

interpretAppEffect
  runtime
  (EvalOutputControl effect next) = do
    result <- runOutputControl runtime effect
    pure (next result)
    
interpretAppEffect
  runtime
  (EvalPigmentsStoreControl effect next) = do
    result <- runPigmentsStoreControl runtime effect
    pure (next result)

-- ...
