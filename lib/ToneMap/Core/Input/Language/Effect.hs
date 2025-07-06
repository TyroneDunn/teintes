module ToneMap.Core.Input.Language.Effect where

import ToneMap.Core.App.Domain ( Result )
import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )


data InputDefinitionF next
  = DefineInput Handle (() -> next)

instance Functor InputDefinitionF where
  fmap g (DefineInput hdl next) = DefineInput hdl (g . next)

type InputDefinitionL a = Free InputDefinitionF a

defineInput :: Handle -> InputDefinitionL ()
defineInput hdl = Free (DefineInput hdl Pure)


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
