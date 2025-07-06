module ToneMap.Core.Output.Language.Effect where

import ToneMap.Core.App.Domain ( Result )
import ToneMap.Core.Output.Domain ( CharGrid, View )
import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

data OutputDefinitionF next
  = DefineOutput Handle (() -> next)

instance Functor OutputDefinitionF where
  fmap g (DefineOutput hdl next) = DefineOutput hdl (g . next)

type OutputDefinitionL a = Free OutputDefinitionF a

defineOutput :: Handle -> OutputDefinitionL ()
defineOutput hdl = Free (DefineOutput hdl Pure)


data OutputControlF next
  = PutView View (Result () -> next)

instance Functor OutputControlF where
  fmap g (PutView view next) = PutView view (g . next)

type OutputControlL a = Free OutputControlF a

putView :: View -> OutputControlL (Result ())
putView view = Free (PutView view Pure)
