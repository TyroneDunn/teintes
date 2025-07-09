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
interpretOutputAssignmentL script = foldFree interpretOutputAssignmentF script

interpretOutputAssignmentF :: OutputAssignmentF a -> IO a
interpretOutputAssignmentF (AssignOutput _ next) = do
  putStrLn "[DEBUG] - OutputAssignmentEffect - Assign Output"
  pure (next ())


interpretOutputControlL :: OutputControlL a -> IO a
interpretOutputControlL script = foldFree interpretOutputControlF script

interpretOutputControlF :: OutputControlF a -> IO a
interpretOutputControlF (PutView _ next) = do
  putStrLn "[DEBUG] - OutputControlEffect - Put View"
  pure (next (success ()))
