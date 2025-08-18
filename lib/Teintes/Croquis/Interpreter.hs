module Teintes.Croquis.Interpreter ( interpretEffectL ) where

import Teintes.Core.App.Language.Effect ( EffectL, EffectF(..) )
import Teintes.Croquis.Pigments.Interpreter ( interpretPigmentsStoreControlL )
import Control.Monad.Free ( foldFree )

interpretEffectL :: EffectL a -> IO a
interpretEffectL = foldFree interpretEffectF

interpretEffectF (ThrowError err next) = do
  putStrLn ("[DEBUG] - Effect - Throw Error - " ++ show err)
  pure (next ())

interpretEffectF (EvalPigmentsStoreControl effect next) = do
  result <- interpretPigmentsStoreControlL effect
  pure (next result)
