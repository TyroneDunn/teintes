module ToneMap.CLI.Runtime
  ( Runtime, newRuntime) where

import ToneMap.Interpreter.Pigments.Worker
import Control.Concurrent ( ThreadId )
import Control.Concurrent.MVar ( MVar )
import Control.Concurrent.Chan ( Chan )

data Runtime = Runtime
  { rtEventChan         :: Chan () -- TODO - replace unit with app event type
  , rtWorkerRefs        :: WorkerRefs
  }

newRuntime :: IO Runtime
newRuntime = do
  eventChan <- newChan
  let workerRefs = WorkerRefs
                     newEmptyMVar
                     newEmptyMVar
                     newEmptyMVar
                     newEmptyMVar
                     newEmptyMVar
  pure (Runtime eventChan workerRefs)

data WorkerRefs = WorkerRefs
  { wrInputWorker         :: MVar InputWorkerRef
  , wrRendererWorker      :: MVar RendererWorkerRef
  , wrColoursStoreWorker  :: MVar ColoursStoreWorkerRef
  , wrMixturesStoreWorker :: MVar MixturesStoreWorkerRef
  , wrPigmentsStoreWorker :: MVar PigmentsStoreWorkerRef
  }
