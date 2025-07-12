module ToneMap.Core.App.EventChan where

import ToneMap.Core.App.Language ( EventL )
import Control.Concurrent.Chan ( Chan, writeChan )

type EventChan = Chan (EventL ())

(<+) :: EventChan -> EventL () -> IO () 
(<+) = writeChan
