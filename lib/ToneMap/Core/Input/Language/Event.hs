module ToneMap.Core.Input.Language.Event where

import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

data InputDeclarationF next
  = DeclareInput Handle (() -> next)

instance Functor InputDeclarationF where
  fmap g (DeclareInput h next) = DeclareInput h (g . next) 

type InputDeclarationL = Free InputDeclarationF

newInputSource handle = Free (DeclareInput handle Pure)


data InputApiF next
  = StartListeningRequested (() -> next)
  | StopListeningRequested (() -> next)

instance Functor InputApiF where
  fmap g (StartListeningRequested next) = StartListeningRequested (g . next)
  fmap g (StopListeningRequested next) = StopListeningRequested (g . next)

type InputApiL = Free InputApiF

startListeningRequest :: InputApiL ()
startListeningRequest = Free (StartListeningRequested Pure)

stopListeningRequest :: InputApiL ()
stopListeningRequest = Free (StopListeningRequested Pure)


data InputEventF next = KeyPressed Char (() -> next)

instance Functor InputEventF where
  fmap g (KeyPressed c next) = KeyPressed c (g . next)

type InputEventL = Free InputEventF

keyPressed :: Char -> InputEventL ()
keyPressed c = Free (KeyPressed c Pure)
