module ToneMap.Core.App.Infrustructure.EventChan
  ( EventChan
  , Chan
  , newChan
  , readChan
  , writeChan ) where

import ToneMap.Core.App.Language ( EventL )
import Control.Concurrent.Chan ( Chan, newChan, readChan, writeChan )

type EventChan = Chan (EventL ())
