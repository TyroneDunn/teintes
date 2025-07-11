module ToneMap.Cli.EventChan where

import ToneMap.Core.App.Language ( EventL )
import Control.Concurrent.Chan ( Chan )

type EventChan = Chan (EventL ())
