module ToneMap.Core.Output.Language.Effect where

import ToneMap.Core.Output.Domain ( View )
import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

type OutputAssignmentL = Free OutputAssignmentF

data OutputAssignmentF next
  = AssignOutput Handle (() -> next)

instance Functor OutputAssignmentF where
  fmap g (AssignOutput hdl next) = AssignOutput hdl (g . next)

assignOutput :: Handle -> OutputAssignmentL ()
assignOutput hdl = Free (AssignOutput hdl Pure)


type OutputControlL = Free OutputControlF

data OutputControlF next
  = PutView View (() -> next)

instance Functor OutputControlF where
  fmap g (PutView view next) = PutView view (g . next)

putView :: View -> OutputControlL ()
putView view = Free (PutView view Pure)
