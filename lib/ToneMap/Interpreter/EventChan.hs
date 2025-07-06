module ToneMap.Interpreter.EventChan where

import ToneMap.Core.App.Language.Event ( Event )
import Control.Concurrent.Chan ( Chan )

type EventChan = Chan (Event ())
