module ToneMap.Core.Output.Language.Effect where

import ToneMap.Core.App.Domain ( Result )
import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )


data DefineOutputSink next
  = DefineOutputSink Handle (() -> next)

instance Functor DefineOutputSink where
  fmap g (DefineOutputSink hdl next) = DefineOutputSink hdl (g . next)

type OutputSinkDefinition a = Free DefineOutputSink a

defineOutputSink :: Handle -> OutputSinkDefinition ()
defineOutputSink hdl = Free (DefineOutputSink hdl Pure)


data View = View

data ControlOutputSink next
  = PutView View (Result () -> next)

instance Functor ControlOutputSink where
  fmap g (PutView view next) = PutView view (g . next)

type OutputSinkControl a = Free ControlOutputSink a

putView :: View -> OutputSinkControl (Result ())
putView view = Free (PutView view Pure)
