module ToneMap.Core.Output.Language.Event where

import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

data OutputDeclarationF next
  = DeclareOutput Handle (() -> next)

instance Functor OutputDeclarationF where
  fmap g (DeclareOutput h next) = DeclareOutput h (g . next) 

type OutputDeclarationL = Free OutputDeclarationF

-- TODO - Append canvas width and height
type Height = Int
type Width = Int
declareOutput :: Handle -> Width -> Height ->  OutputDeclarationL ()
declareOutput handle _w _h = Free (DeclareOutput handle Pure)
