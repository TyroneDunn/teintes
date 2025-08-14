module Teintes.Core.App.Infrustructure.EventChan
  ( EventChan, newChan, readChan, writeChan ) where

import Teintes.Core.App.Language ( EventL )
import Control.Concurrent.Chan ( Chan, newChan, readChan, writeChan )

type EventChan = Chan (EventL ())
