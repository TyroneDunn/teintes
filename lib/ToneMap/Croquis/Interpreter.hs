module ToneMap.Croquis.Interpreter where

import ToneMap.Core.App.Language.Effect
  ( EffectL, EffectF(..) )
import ToneMap.Croquis.Input.Interpreter
  ( interpretInputAssignmentL, interpretInputControlL )
import ToneMap.Croquis.Output.Interpreter
  ( interpretOutputAssignmentL, interpretOutputControlL )
import ToneMap.Croquis.Pigments.Interpreter
  ( interpretPigmentsStoreInitialisationL, interpretPigmentsStoreControlL )

import Control.Monad.Free ( foldFree )

{- FIX
Nested language interpreters cause compilation error. Fails during linker stage.
-}
interpretEffectL :: EffectL a -> IO a
interpretEffectL = foldFree interpretEffectF

interpretEffectF :: EffectF a -> IO a
interpretEffectF (DispatchEvent _event next) = do
  putStrLn "[DEBUG] - Effect - Dispatch Event"
  pure (next ())

interpretEffectF (Empty next) = do
  putStrLn "[DEBUG] - Effect - Empty"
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
  putStrLn ("[DEBUG] - Effect - Eval Input Assignment")
  result <- interpretInputAssignmentL effect
  pure (next result)

interpretEffectF (EvalInputControl effect next) = do
  result <- interpretInputControlL effect
  putStrLn ("[DEBUG] - Effect - Eval Input Control")
  pure (next result)

interpretEffectF (EvalOutputAssignment effect next) = do
  result <- interpretOutputAssignmentL effect
  putStrLn ("[DEBUG] - Effect - Eval Output Assignment")
  pure (next result)

interpretEffectF (EvalOutputControl effect next) = do
  result <- interpretOutputControlL effect
  putStrLn ("[DEBUG] - Effect - Eval Output Control")
  pure (next result)

interpretEffectF (EvalPigmentsStoreInitialisation effect next) = do
  result <- interpretPigmentsStoreInitialisationL effect
  putStrLn ("[DEBUG] - Effect - Eval Pigments Store Initialisation")
  pure (next result)

interpretEffectF (EvalPigmentsStoreControl effect next) = do
  result <- interpretPigmentsStoreControlL effect
  putStrLn ("[DEBUG] - Effect - Eval Pigments Store Control")
  pure (next result)
