module ToneMap.Core.Input.Language.Effect where

import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

data InputAssignmentF next
  = AssignInput Handle (() -> next)

instance Functor InputAssignmentF where
  fmap g (AssignInput hdl next) = AssignInput hdl (g . next)

type InputAssignmentL = Free InputAssignmentF

assignInput :: Handle -> InputAssignmentL ()
assignInput hdl = Free (AssignInput hdl Pure)


data InputControlF next
  = StartListening (() -> next)
  | StopListening  (() -> next)

instance Functor InputControlF where
  fmap g (StartListening next) = StartListening (g . next)
  fmap g (StopListening  next) = StopListening  (g . next)

type InputControlL a = Free InputControlF a

startListening :: InputControlL ()
startListening = Free (StartListening Pure)

stopListening :: InputControlL ()
stopListening = Free (StopListening Pure)
