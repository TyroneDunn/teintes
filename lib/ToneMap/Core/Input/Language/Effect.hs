{-# LANGUAGE GADTs #-}
module ToneMap.Core.Input.Language.Effect where

import ToneMap.Core.App.Domain ( ID, Result )
import ToneMap.Core.Pigments.Domain ( Pigment, PigmentsMap )
import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )


data DefineInputSouce next
  = DefineInputSource Handle (() -> next)

instance Functor DefineInputSource where
  fmap g (DefineInputSource hdl next) = DefineInputSource hdl (g . next)

type InputSourceDefinition a = Free DefineInputSource a

defineInputSource :: Handle -> InputSourceDefinition ()
defineInputSource hdl = Free (DefineInputSource hdl Pure)


data ControlInputSource next
  = StartListening :: Result () -> next
  | StopListening  :: Result () -> next

instance Functor ControlInputSource where
  fmap g (StartListening next) = StartListening (g . next)
  fmap g (StopListening  next) = StopListening  (g . next)

type InputSourceControl a = Free ControlInputSource a

startListening :: InputSourceControl ()
startListening = Free (StartListening Pure)

stopListening :: InputSourceControl ()
stopListening = Free (StopListening Pure)
