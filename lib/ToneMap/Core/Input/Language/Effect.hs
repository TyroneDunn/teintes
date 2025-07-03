module ToneMap.Core.Input.Language.Effect where

import ToneMap.Core.App.Domain ( Result )
import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )


data DefineInput next
  = DefineInput Handle (() -> next)

instance Functor DefineInput where
  fmap g (DefineInput hdl next) = DefineInput hdl (g . next)

type InputDefinition a = Free DefineInput a

defineInput :: Handle -> InputDefinition ()
defineInput hdl = Free (DefineInput hdl Pure)


data ControlInput next
  = StartListening (Result () -> next)
  | StopListening  (Result () -> next)

instance Functor ControlInput where
  fmap g (StartListening next) = StartListening (g . next)
  fmap g (StopListening  next) = StopListening  (g . next)

type InputControl a = Free ControlInput a

startListening :: InputControl (Result ())
startListening = Free (StartListening Pure)

stopListening :: InputControl (Result ())
stopListening = Free (StopListening Pure)
