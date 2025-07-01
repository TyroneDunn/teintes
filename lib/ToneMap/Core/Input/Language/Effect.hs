module ToneMap.Core.Input.Language.Effect where

import ToneMap.Core.App.Domain ( Result )
import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )


data DefineInputSource next
  = DefineInputSource Handle (() -> next)

instance Functor DefineInputSource where
  fmap g (DefineInputSource hdl next) = DefineInputSource hdl (g . next)

type InputSourceDefinition a = Free DefineInputSource a

defineInputSource :: Handle -> InputSourceDefinition ()
defineInputSource hdl = Free (DefineInputSource hdl Pure)


data ControlInputSource next
  = StartListening (Result () -> next)
  | StopListening  (Result () -> next)

instance Functor ControlInputSource where
  fmap g (StartListening next) = StartListening (g . next)
  fmap g (StopListening  next) = StopListening  (g . next)

type InputSourceControl a = Free ControlInputSource a

startListening :: InputSourceControl (Result ())
startListening = Free (StartListening Pure)

stopListening :: InputSourceControl (Result ())
stopListening = Free (StopListening Pure)
