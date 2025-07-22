{-# LANGUAGE GADTs #-}
module ToneMap.Core.Input.Language.Event where

import Control.Monad.Free ( Free(..) )
import System.IO ( Handle )

type InputL = Free InputF

data InputF next
  = forall a. ParseInputConfiguration (InputConfigurationL a) (a -> next)
  | forall a. ParseInputApiEvent (InputApiL a) (a -> next)
  | forall a. ParseInputEvent (InputEventL a) (a -> next)

instance Functor InputF where
  fmap g (ParseInputConfiguration script next) = ParseInputConfiguration script (g . next)
  fmap g (ParseInputApiEvent script next)      = ParseInputApiEvent script (g . next)
  fmap g (ParseInputEvent script next)         = ParseInputEvent script (g . next)

parseInputConfiguration :: InputConfigurationL a -> InputL a
parseInputConfiguration script = Free (ParseInputConfiguration script Pure)

parseInputApiEvent :: InputApiL a -> InputL a
parseInputApiEvent script = Free (ParseInputApiEvent script Pure)

parseInputEvent :: InputEventL a -> InputL a
parseInputEvent script = Free (ParseInputEvent script Pure)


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
