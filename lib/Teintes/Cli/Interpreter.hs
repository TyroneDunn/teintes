module Teintes.Cli.Interpreter where

import Teintes.Core.App
import Teintes.Cli.Error
import Teintes.Cli.Colours.Interpreter
import Teintes.Cli.Mixtures.Interpreter
import Teintes.Cli.Pigments.Interpreter
import Control.Monad.Free ( foldFree )

interpretEffectL :: EffectL a -> IO a
interpretEffectL = foldFree interpretEffectF

interpretEffectF :: EffectF a -> IO a

interpretEffectF (ThrowError err next) = do
  putStrLn (formatError err)
  pure (next ())
    
interpretEffectF (EvalColoursStoreControl effect next) = do
  result <- interpretColoursStoreControlL effect
  pure (next result)

interpretEffectF (EvalMixturesStoreControl effect next) = do
  result <- interpretMixturesStoreControlL effect
  pure (next result)

interpretEffectF (EvalPigmentsStoreControl effect next) = do
  result <- interpretPigmentsStoreControlL effect
  pure (next result)
