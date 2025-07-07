module ToneMap.Core.Output.Language.Effect where

import ToneMap.Core.App.Domain ( Result )
import ToneMap.Core.Output.Domain ( CharGrid, View )
import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

data OutputAssignmentF next
  = AssignOutput Handle (() -> next)

instance Functor OutputAssignmentF where
  fmap g (AssignOutput hdl next) = AssignOutput hdl (g . next)

type OutputAssignmentL a = Free OutputAssignmentF a

assignOutput :: Handle -> OutputAssignmentL ()
assignOutput hdl = Free (AssignOutput hdl Pure)


data OutputControlF next
  = PutView View (Result () -> next)

instance Functor OutputControlF where
  fmap g (PutView view next) = PutView view (g . next)

type OutputControlL a = Free OutputControlF a

putView :: View -> OutputControlL (Result ())
putView view = Free (PutView view Pure)
