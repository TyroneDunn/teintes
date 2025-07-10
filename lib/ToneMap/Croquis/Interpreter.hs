module ToneMap.Croquis.Interpreter where

import ToneMap.Core.App.Language.Effect
  ( EffectL(..), EffectF(..) )
import ToneMap.Croquis.Input.Interpreter
  ( interpretInputAssignmentL, interpretInputControlL )
import Control.Monad.Free ( foldFree )

{- FIX
Nested language interpreters cause compilation error. Fails during linker stage.
-}
interpret :: EffectL a -> IO a
interpret (EffectL script)
 = foldFree interpretAppF script

interpretAppF :: EffectF a -> IO a
interpretAppF (DispatchEvent _event next) = do
  putStrLn "[DEBUG] - Effect - Dispatch Event"
  pure (next ())

interpretAppF (Empty next) = do
  putStrLn "[DEBUG] - Effect - Empty"
  pure (next ())

interpretAppF (Render _rdata next) = do
  putStrLn ("[DEBUG] - Effect - Render")
  pure (next ())

interpretAppF (TerminateApp next) = do
  putStrLn "[DEBUG] - Effect - Terminate App"
  pure (next ())

interpretAppF (ThrowError err next) = do
  putStrLn ("[DEBUG] - Effect - Throw Error - " ++ show err)
  pure (next ())

interpretAppF (EvalInputAssignment effect next) = do
  putStrLn ("[DEBUG] - Effect - Eval Input Assignment")
  result <- interpretInputAssignmentL effect
  pure (next result)

interpretAppF (EvalInputControl effect next) = do
  result <- interpretInputControlL effect
  putStrLn ("[DEBUG] - Effect - Eval Input Control")
  pure (next result)

interpretAppF (EvalOutputAssignment _effect next) = do
-- result <- interpretOutputAssignmentL effect
  putStrLn ("[DEBUG] - Effect - Eval Output Assignment")
  pure (next undefined)

interpretAppF (EvalOutputControl _effect next) = do
-- result <- interpretOutputControlL effect
  putStrLn ("[DEBUG] - Effect - Eval Output Control")
  pure (next undefined)

interpretAppF (EvalPigmentsStoreControl _effect next) = do
-- result <- interpretPigmentsStoreControlL effect
  putStrLn ("[DEBUG] - Effect - Eval Pigments Store Control")
  pure (next undefined)
