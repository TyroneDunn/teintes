module ToneMap.Croquis.Input.Interpreter
  ( interpretInputAssignmentL, interpretInputControlL ) where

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
  putStrLn "[DEBUG] - Effect - Input Assignment - Assign Input"
  pure (next ())


interpretInputControlL :: InputControlL a -> IO a
interpretInputControlL script = foldFree interpretInputControlF script

interpretInputControlF :: InputControlF a -> IO a
interpretInputControlF (StartListening next) = do
  putStrLn "[DEBUG] - Effect - Input Control - Start Listening"
  pure (next ())

interpretInputControlF (StopListening next) = do
  putStrLn "[DEBUG] - Effect - Input Control - Stop Listening"
  pure (next ())
