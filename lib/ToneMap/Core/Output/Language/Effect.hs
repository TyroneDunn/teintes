module ToneMap.Core.Output.Language.Effect where

import ToneMap.Core.Output.Domain.CharGrid
import ToneMap.Core.App.Domain ( Result )
import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

data DefineOutput next
  = DefineOutput Handle (() -> next)

instance Functor DefineOutput where
  fmap g (DefineOutput hdl next) = DefineOutput hdl (g . next)

type OutputDefinition a = Free DefineOutput a

defineOutput :: Handle -> OutputDefinition ()
defineOutput hdl = Free (DefineOutput hdl Pure)


data View
  = CliView CharGrid

data ControlOutput next
  = PutView View (Result () -> next)

instance Functor ControlOutput where
  fmap g (PutView view next) = PutView view (g . next)

type OutputControl a = Free ControlOutput a

putView :: View -> OutputControl (Result ())
putView view = Free (PutView view Pure)
