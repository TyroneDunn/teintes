module Teintes.EDSL.Interpreter where

import Teintes.EDSL.App
import Teintes.EDSL.Colours.Interpreter
import Teintes.EDSL.Mixtures.Interpreter
import Teintes.EDSL.Pigments.Interpreter
import Teintes.EDSL.Error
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
