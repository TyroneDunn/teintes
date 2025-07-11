module ToneMap.Croquis.Output.Interpreter
  ( interpretOutputAssignmentL, interpretOutputControlL ) where

import ToneMap.Core.App.Domain ( success )
import ToneMap.Core.Output.Language
  ( OutputAssignmentF(..)
  , OutputAssignmentL
  , OutputControlF(..)
  , OutputControlL )
import Control.Monad.Free ( foldFree )

interpretOutputAssignmentL :: OutputAssignmentL a -> IO a
interpretOutputAssignmentL = foldFree interpretOutputAssignmentF

interpretOutputAssignmentF :: OutputAssignmentF a -> IO a
interpretOutputAssignmentF (AssignOutput _hdl next) = do
  putStrLn "[DEBUG] - Effect - Output Assignment - Assign Output"
  pure (next ())


interpretOutputControlL :: OutputControlL a -> IO a
interpretOutputControlL = foldFree interpretOutputControlF

interpretOutputControlF :: OutputControlF a -> IO a
interpretOutputControlF (PutView _view next) = do
  putStrLn "[DEBUG] - Effect - Output Control - Put View"
  pure (next (success ()))
