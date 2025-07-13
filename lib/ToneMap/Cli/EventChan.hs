module ToneMap.Cli.EventChan where

import ToneMap.Core.App ( EventL )
import Control.Concurrent.Chan ( Chan )

type EventChan = Chan (EventL ())
