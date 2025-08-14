module Teintes.Croquis.Interpreter ( interpretEffectL ) where

import Teintes.Core.App.Language.Effect ( EffectL, EffectF(..) )
import Teintes.Croquis.Pigments.Interpreter
  ( interpretPigmentsStoreInitialisationL, interpretPigmentsStoreControlL )
import Control.Monad.Free ( foldFree )

interpretEffectL :: EffectL a -> IO a
interpretEffectL = foldFree interpretEffectF

interpretEffectF :: EffectF a -> IO a
interpretEffectF (DispatchEvent _event next) = do
  putStrLn "[DEBUG] - Effect - Dispatch Event"
  pure (next ())

interpretEffectF (Render _rdata next) = do
  putStrLn ("[DEBUG] - Effect - Render")
  pure (next ())

interpretEffectF (TerminateApp next) = do
  putStrLn "[DEBUG] - Effect - Terminate App"
  pure (next ())

interpretEffectF (ThrowError err next) = do
  putStrLn ("[DEBUG] - Effect - Throw Error - " ++ show err)
  pure (next ())

interpretEffectF (EvalPigmentsStoreInitialisation effect next) = do
  result <- interpretPigmentsStoreInitialisationL effect
  pure (next result)

interpretEffectF (EvalPigmentsStoreControl effect next) = do
  result <- interpretPigmentsStoreControlL effect
  pure (next result)
