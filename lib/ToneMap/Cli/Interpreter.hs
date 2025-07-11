module ToneMap.Cli.Interpreter where

import ToneMap.Core.App.Language.Effect
  ( EffectL(..), EffectF(..) )
import ToneMap.Cli.Runtime ( Runtime(..) )
import ToneMap.Cli.Input.Interpreter
  ( runInputAssignment, runInputControl )
import ToneMap.Cli.CliOutput.Interpreter
  ( runOutputAssignment, runOutputControl )
import ToneMap.Cli.Pigments.Interpreter
  ( runPigmentsStoreControl )
import Control.Monad.Free ( foldFree )

interpretEffectL :: Runtime -> EffectL a -> IO a
interpretEffectL runtime = foldFree (interpretEffectF runtime)

interpretEffectF :: Runtime -> EffectF a -> IO a

interpretEffectF
  (Runtime _eventChan _)
  (ThrowError _err next) = do
    -- writeChan eventChan (requestRender (RenderError err))
    pure (next ())

interpretEffectF
  (Runtime _eventChan _)
  (Render _ next) = do
    -- writeChan eventChan (requestRender rd)
    pure (next ())

interpretEffectF
  runtime
  (EvalInputAssignment effect next) = do
    result <- runInputAssignment runtime effect
    pure (next result)

interpretEffectF
  runtime
  (EvalInputControl effect next) = do
    result <- runInputControl runtime effect
    pure (next result)

interpretEffectF
  runtime
  (EvalOutputAssignment effect next) = do
    result <- runOutputAssignment runtime effect
    pure (next result)

interpretEffectF
  runtime
  (EvalOutputControl effect next) = do
    result <- runOutputControl runtime effect
    pure (next result)
    
interpretEffectF
  runtime
  (EvalPigmentsStoreControl effect next) = do
    result <- runPigmentsStoreControl runtime effect
    pure (next result)

-- ...
