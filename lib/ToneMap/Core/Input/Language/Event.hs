module ToneMap.Core.Input.Language.Event where

import ToneMap.Core.App.Language.Effect ( Effect )
import Control.Monad.Free ( Free(..) )

data InputEventF next
  = KeyPressed Char (() -> next)

instance Functor InputEventF where
  fmap g (KeyPressed c next) = KeyPressed c (g . next)

type InputEventL a = Free InputEventF a

keyPressed :: Char -> InputEventL ()
keyPressed c = Free (KeyPressed c Pure)
