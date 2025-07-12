module ToneMap.Croquis.Interpreter ( interpretEffectL ) where

import ToneMap.Core.App.Language.Effect ( EffectL, EffectF(..) )
import ToneMap.Croquis.Input.Interpreter
  ( interpretInputAssignmentL, interpretInputControlL )
import ToneMap.Croquis.Output.Interpreter
  ( interpretOutputAssignmentL, interpretOutputControlL )
import ToneMap.Croquis.Pigments.Interpreter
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

interpretEffectF (EvalInputAssignment effect next) = do
  result <- interpretInputAssignmentL effect
  pure (next result)

interpretEffectF (EvalInputControl effect next) = do
  result <- interpretInputControlL effect
  pure (next result)

interpretEffectF (EvalOutputAssignment effect next) = do
  result <- interpretOutputAssignmentL effect
  pure (next result)

interpretEffectF (EvalOutputControl effect next) = do
  result <- interpretOutputControlL effect
  pure (next result)

interpretEffectF (EvalPigmentsStoreInitialisation effect next) = do
  result <- interpretPigmentsStoreInitialisationL effect
  pure (next result)

interpretEffectF (EvalPigmentsStoreControl effect next) = do
  result <- interpretPigmentsStoreControlL effect
  pure (next result)
