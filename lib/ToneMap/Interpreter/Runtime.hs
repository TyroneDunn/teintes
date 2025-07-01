module ToneMap.Interpreter.Runtime
  ( Runtime(..), newRuntime, EventChan ) where

import ToneMap.Interpreter.EventChan ( EventChan )
import ToneMap.Interpreter.Input.Worker ( InputWorker )
import Control.Concurrent.MVar ( MVar, newEmptyMVar )
import Control.Concurrent.Chan ( newChan )

data Runtime = Runtime
  { rtEventChan         :: EventChan
  , rtWorkerRefs        :: WorkerRefs
  }

newRuntime :: IO Runtime
newRuntime = do
  eventChan <- newChan
  iwVar     <- newEmptyMVar
  let workerRefs = WorkerRefs
                     iwVar
  pure (Runtime eventChan workerRefs)

data WorkerRefs = WorkerRefs
  { wrInputWorker         :: MVar InputWorker
--  , wrRendererWorker      :: MVar RendererWorkerRef
--  , wrColoursStoreWorker  :: MVar ColoursStoreWorkerRef
--  , wrMixturesStoreWorker :: MVar MixturesStoreWorkerRef
--  , wrPigmentsStoreWorker :: MVar PigmentsStoreWorkerRef
  }
