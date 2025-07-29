module ToneMap.Croquis.Output.Interpreter
  ( interpretOutputAssignmentL ) where

import ToneMap.Core.Output.Language ( OutputAssignmentL, OutputAssignmentF(..) )
import Control.Monad.Free ( foldFree )

interpretOutputAssignmentL :: OutputAssignmentL a -> IO a
interpretOutputAssignmentL = foldFree interpretOutputAssignmentF

interpretOutputAssignmentF :: OutputAssignmentF a -> IO a
interpretOutputAssignmentF (AssignOutput _hdl next) = do
  putStrLn "[DEBUG] - Croquis - Output Assignment - Assign Output"
  pure (next ())
