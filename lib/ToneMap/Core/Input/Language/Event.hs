module ToneMap.Core.Input.Language.Event where

import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

type InputConfigurationL = Free InputConfigurationF

data InputConfigurationF next = ConfigureInput Handle (() -> next)

instance Functor InputConfigurationF where
  fmap g (ConfigureInput h next) = ConfigureInput h (g . next) 

configInput :: Handle -> InputConfigurationL ()
configInput handle = Free (ConfigureInput handle Pure)


type InputApiL = Free InputApiF

data InputApiF next
  = StartListeningRequest (() -> next)
  | StopListeningRequest (() -> next)

instance Functor InputApiF where
  fmap g (StartListeningRequest next) = StartListeningRequest (g . next)
  fmap g (StopListeningRequest next) = StopListeningRequest (g . next)

requestStartListening :: InputApiL ()
requestStartListening = Free (StartListeningRequest Pure)

requestStopListening :: InputApiL ()
requestStopListening = Free (StopListeningRequest Pure)


type InputEventL = Free InputEventF

data InputEventF next = KeyPressed Char (() -> next)

instance Functor InputEventF where
  fmap g (KeyPressed c next) = KeyPressed c (g . next)

keyPressed :: Char -> InputEventL ()
keyPressed c = Free (KeyPressed c Pure)
