module ToneMap.Croquis.Input.Interpreter
  ( interpretInputAssignmentL, runInputControl ) where

import ToneMap.Core.App.Domain ( success )
import ToneMap.Core.Input.Language
  ( InputAssignmentF(..)
  , InputAssignmentL
  , InputControlF(..)
  , InputControlL )
import Control.Monad.Free ( foldFree )

interpretInputAssignmentL :: InputAssignmentL a -> IO a
interpretInputAssignmentL script = foldFree interpretInputAssignmentF script

interpretInputAssignmentF :: InputAssignmentF a -> IO a
interpretInputAssignmentF (AssignInput _ next) = do
  putStrLn "[DEBUG] - InputAssignmentEffect - Assign Input"
  pure (next ())


runInputControl :: InputControlL a -> IO a
runInputControl script = foldFree interpretInputControlF script

interpretInputControlF :: InputControlF a -> IO a
interpretInputControlF (StartListening next) = do
  putStrLn "[DEBUG] - InputControlEffect - Start Listening"
  pure (next (success ()))

interpretInputControlF (StopListening next) = do
  putStrLn "[DEBUG] - InputControlEffect - Stop Listening"
  pure (next (success ()))
