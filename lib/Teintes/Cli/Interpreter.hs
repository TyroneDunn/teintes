module Teintes.Cli.Interpreter where

import Teintes.Core.App.Language.Effect ( EffectL, EffectF(..) )
import Teintes.Core.App.Domain ( Error(..) )
import Teintes.Cli.Runtime ( Runtime(..) )
import Teintes.Cli.Colours.Interpreter ( interpretColoursStoreControlL )
import Teintes.Cli.Mixtures.Interpreter ( interpretMixturesStoreControlL )
import Teintes.Cli.Pigments.Interpreter ( interpretPigmentsStoreInitialisationL, interpretPigmentsStoreControlL )
import Control.Monad.Free ( foldFree )
import System.Exit ( exitSuccess )

interpretEffectL :: Runtime -> EffectL a -> IO a
interpretEffectL runtime = foldFree (interpretEffectF runtime)

interpretEffectF :: Runtime -> EffectF a -> IO a
interpretEffectF (Runtime _eventChan _) (DispatchEvent _event next) = do
  putStrLn "[DEBUG] - Teintes.Cli.Interpreter - Dispatch Event"
  pure (next ())

interpretEffectF (Runtime _eventChan _) (Render _ next) = do
  putStrLn "[DEBUG] - Teintes.Cli.Interpreter - Render"
  pure (next ())

-- TODO - Ensure refs are disposed of safely
interpretEffectF _ (TerminateApp _) = exitSuccess

interpretEffectF (Runtime _eventChan _) (ThrowError UnhandledEvent next) = do
  putStrLn "[DEBUG] - Teintes.Cli.Interpreter - Error - Unhandled Event"
  pure (next ())

interpretEffectF (Runtime _eventChan _) (ThrowError err next) = do
    --putStrLn "[DEBUG] - Teintes.Cli.Interpreter - Error"
  putStrLn (show err)
  pure (next ())
    
interpretEffectF runtime (EvalColoursStoreControl effect next) = do
  result <- interpretColoursStoreControlL runtime effect
  pure (next result)

interpretEffectF runtime (EvalMixturesStoreControl effect next) = do
  result <- interpretMixturesStoreControlL runtime effect
  pure (next result)

interpretEffectF runtime (EvalPigmentsStoreInitialisation effect next) = do
  result <- interpretPigmentsStoreInitialisationL runtime effect
  pure (next result)
    
interpretEffectF runtime (EvalPigmentsStoreControl effect next) = do
  result <- interpretPigmentsStoreControlL runtime effect
  pure (next result)
