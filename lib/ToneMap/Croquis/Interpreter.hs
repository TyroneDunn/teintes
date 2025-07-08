module ToneMap.Croquis.Interpreter where

import ToneMap.Core.App.Language.Effect ( EffectL(..), EffectF(..) )
import ToneMap.Croquis.Input.Interpreter ( interpretInputAssignmentL, runInputControl )
import Control.Monad.Free ( foldFree )

interpret :: EffectL a -> IO a
interpret (EffectL script)
 = foldFree interpretAppF script

interpretAppF :: EffectF a -> IO a
interpretAppF (DispatchEvent ev next) = do
  putStrLn "[DEBUG] - Effect - Dispatch Event"
  pure (next ())

interpretAppF (Empty next) = do
  putStrLn "[DEBUG] - Effect - Empty"
  pure (next ())

interpretAppF (ThrowError err next) = do
  putStrLn ("[DEBUG] - Effect - Throw Error - " ++ show err)
  pure (next ())

interpretAppF (Render rd next) = do
  putStrLn ("[DEBUG] - Effect - Render")
  pure (next ())

interpretAppF (TerminateApp next) = do
  putStrLn "[DEBUG] - Effect - Terminate App"
  pure (next ())

interpretAppF (EvalInputAssignment effect next) = do
  putStrLn ("[DEBUG] - Effect - Eval Input Assignment")
  result <- interpretInputAssignmentL effect
  pure (next result)

interpretAppF (EvalInputControl effect next) = do
-- result <- runInputControl runtime effect                 --       foldFree interpretation fails at linker stage 
  putStrLn ("[DEBUG] - Effect - Eval Input Control")
  pure (next undefined)

interpretAppF (EvalOutputAssignment effect next) = do
-- result <- runOutputAssignment runtime effect             --       foldFree interpretation fails at linker stage 
  putStrLn ("[DEBUG] - Effect - Eval Output Assignment")
  pure (next undefined)

interpretAppF (EvalOutputControl effect next) = do
-- result <- runOutputControl runtime effect                --       foldFree interpretation fails at linker stage 
  putStrLn ("[DEBUG] - Effect - Eval Output Control")
  pure (next undefined)

interpretAppF (EvalPigmentsStoreControl effect next) = do
-- result <- runPigmentsStoreControl runtime effect         --       foldFree interpretation fails at linker stage 
  putStrLn ("[DEBUG] - Effect - Eval Pigments Store Control")
  pure (next undefined)
