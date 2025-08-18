module Teintes.Cli.Interpreter where

import Teintes.Core.App.Language.Effect ( EffectL, EffectF(..) )
import Teintes.Core.App.Domain ( Error(..) )
import Teintes.Cli.Error
import Teintes.Cli.Colours.Interpreter ( interpretColoursStoreControlL )
import Teintes.Cli.Mixtures.Interpreter ( interpretMixturesStoreControlL )
import Teintes.Cli.Pigments.Interpreter ( interpretPigmentsStoreInitialisationL, interpretPigmentsStoreControlL )
import Control.Monad.Free ( foldFree )
import System.Exit ( exitSuccess )

-- TODO - Remove unused effects
-- render, dispatch event, terminate app
interpretEffectL :: EffectL a -> IO a
interpretEffectL = foldFree interpretEffectF

interpretEffectF :: EffectF a -> IO a
interpretEffectF (DispatchEvent _event next) = do
  putStrLn "[DEBUG] - Teintes.Cli.Interpreter - Dispatch Event"
  pure (next ())

interpretEffectF (Render _ next) = do
  putStrLn "[DEBUG] - Teintes.Cli.Interpreter - Render"
  pure (next ())

interpretEffectF (TerminateApp _) = exitSuccess

interpretEffectF (ThrowError err next) = do
  putStrLn (formatError err)
  pure (next ())
    
interpretEffectF (EvalColoursStoreControl effect next) = do
  result <- interpretColoursStoreControlL effect
  pure (next result)

interpretEffectF (EvalMixturesStoreControl effect next) = do
  result <- interpretMixturesStoreControlL effect
  pure (next result)

interpretEffectF (EvalPigmentsStoreInitialisation effect next) = do
  result <- interpretPigmentsStoreInitialisationL effect
  pure (next result)
    
interpretEffectF (EvalPigmentsStoreControl effect next) = do
  result <- interpretPigmentsStoreControlL effect
  pure (next result)
