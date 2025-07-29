module ToneMap.Core.Output.Language.Effect where

import ToneMap.Core.Output.Domain ( View )
import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

type OutputAssignmentL = Free OutputAssignmentF

data OutputAssignmentF next = AssignOutput Handle (() -> next)

instance Functor OutputAssignmentF where
  fmap g (AssignOutput handle next) = AssignOutput handle (g . next)

assignOutput :: Handle -> OutputAssignmentL ()
assignOutput handle = Free (AssignOutput handle Pure)
