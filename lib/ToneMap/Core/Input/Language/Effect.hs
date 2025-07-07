module ToneMap.Core.Input.Language.Effect where

import ToneMap.Core.App.Domain ( Result )
import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )


data InputAssignmentF next
  = AssignInput Handle (() -> next)

instance Functor InputAssignmentF where
  fmap g (AssignInput hdl next) = AssignInput hdl (g . next)

type InputAssignmentL a = Free InputAssignmentF a

assignInput :: Handle -> InputAssignmentL ()
assignInput hdl = Free (AssignInput hdl Pure)


data InputControlF next
  = StartListening (Result () -> next)
  | StopListening  (Result () -> next)

instance Functor InputControlF where
  fmap g (StartListening next) = StartListening (g . next)
  fmap g (StopListening  next) = StopListening  (g . next)

type InputControlL a = Free InputControlF a

startListening :: InputControlL (Result ())
startListening = Free (StartListening Pure)

stopListening :: InputControlL (Result ())
stopListening = Free (StopListening Pure)
