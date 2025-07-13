module ToneMap.Core.App.EventChan
  ( EventChan
  , Chan
  , readChan
  , writeChan ) where

import ToneMap.Core.App.Language ( EventL )
import Control.Concurrent.Chan ( Chan, readChan, writeChan )

type EventChan = Chan (EventL ())
