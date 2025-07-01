module ToneMap.Interpreter.Input.Control where

import Control.Concurrent ( ThreadId )
import Control.Concurrent.MVar ( MVar )
import System.IO ( Handle )

data InputWorker = InputWorker
  { iwThreadID   :: ThreadID
  , iwRequestVar :: MVar InputWorkerRequest
  }

data InputWorkerRequest
  = StartListening StartListeningResponse
  | StopListening StopListeningResponse

type StartListeningResponse = MVar ()
type StopListeningResponse  = MVar ()
