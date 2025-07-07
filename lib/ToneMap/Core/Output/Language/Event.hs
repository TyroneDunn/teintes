module ToneMap.Core.Output.Language.Event where

import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

data OutputDeclarationF next
  = DeclareOutput Handle (() -> next)

instance Functor OutputDeclarationF where
  fmap g (DeclareOutput h next) = DeclareOutput h (g . next) 

type OutputDeclarationL = Free OutputDeclarationF

newOutputSource :: Handle -> OutputDeclarationL ()
newOutputSource handle = Free (DeclareOutput handle Pure)
