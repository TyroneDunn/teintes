module Teintes.InternalDSL.Interpreter where

import Teintes.InternalDSL.App
import Teintes.InternalDSL.Colours.Interpreter
import Teintes.InternalDSL.Mixtures.Interpreter
import Teintes.InternalDSL.Pigments.Interpreter
import Teintes.InternalDSL.Error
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
