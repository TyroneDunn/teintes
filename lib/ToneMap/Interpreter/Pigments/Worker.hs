module ToneMap.Interpreter.Pigments.Worker where

import ToneMap.Core.App.Domain ( ID, Result )
import ToneMap.Core.Pigments.Domain ( Pigment, PigmentsMap )
import Control.Concurrent ( ThreadId )
import Control.Concurrent.MVar ( MVar )

data PigmentsStoreWorkerRef = PigmentsStoreWorkerRef
  { psaThreadID :: ThreadId
  , psaRequestVar :: MVar PigmentsStoreWorkerRequest
  }

data PigmentsStoreWorkerRequest
  = GetPigments (MVar (Result PigmentsMap))
  | GetPigment ID (MVar (Result Pigment))

type PigmentsStoreWorkerInbox = MVar PigmentsStoreWorkerRequest

type PigmentsFileStoreWorker
  =  FilePath
  -> PigmentsStoreWorkerInbox
  -> IO ()
