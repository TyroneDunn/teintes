{-# LANGUAGE GADTs #-}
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

data OutputControl a where
  PutView :: View -> OutputControl (Result ())

putView :: View -> OutputControl (Result ())
putView = PutView
